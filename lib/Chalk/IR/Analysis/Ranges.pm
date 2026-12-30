# ABOUTME: Chalk::IR::Analysis::Ranges: the interval each integer value of a program is in, which T2 asks for
# ABOUTME: before it uses a machine word's + - * for one. It reads the types; run it once they are final.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Analysis;
use Chalk::IR::Graph;

class Chalk::IR::Analysis::Ranges :isa(Chalk::IR::Analysis) {

# run(\%graphs) -> \%graphs, each integer value with its interval on it.
sub run ( $class, $graphs ) {
    integer_intervals( map { $_->returns->@* } grep { $_ } values %$graphs );
    return $graphs;
}

# ============================================================================
# INTEGER INTERVALS -- range analysis over the program's integer values.
#
# WHAT IT ANSWERS. For each value that is a whole number (_iv_whole), an interval [lo, hi] that
# holds perl's value of it, or none (nothing proven). A target holding an
# integer in a machine word asks here before it uses a plain word op: perl's
# integers do not wrap -- past IV_MAX an integer + - * is a UV, past UV_MAX an
# NV (pp_add, pp_subtract, pp_multiply) -- so a word op is perl's only where
# the interval proves the result an IV. Anywhere else the target takes the
# general path that makes perl's IV, UV or NV.
#
# WHERE IT LIVES (docs/plans/2026-08-31-t2-is-a-narrowing-analysis.md, "SSA
# does most of the work for intervals"): "this value is in 0..255" is
# target-independent, so it is T1's; each value is defined once, so an
# interval attaches to the DEFINITION and no later mutation invalidates it.
# Loop-carried values need a widening at the Phi -- one known place.
#
# THE DOMAIN. lo and hi are native integers within [IV_MIN, IV_MAX], undef
# for -inf / +inf; a node not modelled has no interval (anything). A bound
# that would leave the IV range is undef: it SATURATES. Nothing asks of a
# value past the IV range -- T2 asks whether one is an IV (int_is_iv) and
# whether it is within 2**53 (int_within), each to take a faster path where
# it may, the general one where not -- so a bound past it would answer
# nothing. Every bound is computed exactly (_iv_add, _iv_sub, _iv_mul check
# against the edge before they compute).
#
# AN NV'S ROUNDING bounds nothing kept. perl does + - * in NVs only where an
# operand or the exact result is past [IV_MIN, UV_MAX] (an integral NV within
# it is taken as the integer): such a value is on a side the interval leaves
# unbounded, and at least 2**63 in size there -- past every bound kept, by
# more than an NV of that size rounds. Each kept bound still holds of it.
#
# THE ALGORITHM. Round-robin to a post-fixpoint, widening a loop Phi's bound
# to infinity the second time it moves; then a few narrowing rounds, each
# taking a node's new interval only where it lies within the old. A loop's
# test bounds its Phi for the nodes evaluated only in its body (the loop is
# entered only where the test held): `$i < $n` gives $i <= hi($n) - 1 there,
# which is what keeps a counter's `$i + 1` an IV. Sound throughout: nothing is
# guessed, a node it cannot model is anything.
# ============================================================================
# WHERE THE ANSWERS ARE KEPT. On the nodes: a value's interval in its
# int_interval, and a Return's intervals_analysed once its program has been
# run. Each lives and dies with its node, so no table beside the graph is
# needed, and nothing outside chalk is loaded (CLAUDE.md constraint 5).
use constant { IV_MAX => 9223372036854775807, IV_MIN => -9223372036854775807 - 1 };

# int_interval($node) -> ($lo, $hi) perl's value of $node lies in (each
# within [IV_MIN, IV_MAX], undef for unbounded), or () where nothing is proven.
sub int_interval ($node) {
    return () unless blessed($node) && $node->can('int_interval');
    my $iv = $node->int_interval // return ();
    return ( $iv->[0], $iv->[1] );
}

# int_within($node, $lo, $hi) -> true where $node's interval is proven
# within [$lo, $hi] (integers, or decimal strings an IV holds).
sub int_within ($node, $lo, $hi) {
    my ( $a, $b ) = int_interval($node) or return 0;
    return 0 unless defined $a && defined $b;
    return $a >= $lo && $b <= $hi ? 1 : 0;
}

# decimal_is_iv($decimal) -> an IV holds the integer the decimal string
# ([-+]?\d+, leading zeros and all) spells: within [IV_MIN, IV_MAX]. Asked of
# its digits -- by count, then as strings of one length -- never of an NV,
# which rounds past 2**53.
sub decimal_is_iv ($d) {
    my ( $sign, $digits ) = $d =~ /\A([-+]?)0*(\d+)\z/ or return false;
    my $edge = $sign eq '-' ? '9223372036854775808' : '9223372036854775807';
    return length $digits < 19 || length $digits == 19 && $digits le $edge;
}

# int_is_iv($node) -> true where $node is proven an IV (within [IV_MIN, IV_MAX]).
sub int_is_iv ($node) { return int_within( $node, IV_MIN, IV_MAX ) }

# integer_intervals(@returns): the analysis, over every node of the programs
# the Returns end (Chalk::IR::Graph::program_nodes: callees included). A
# Return already analysed is not again.
sub integer_intervals (@returns) {
    my @todo = grep { blessed($_) && $_->can('intervals_analysed') && !$_->intervals_analysed } @returns;
    return unless @todo;
    my ( %seen, @nodes );
    for my $r (@todo) {
        push @nodes, grep { !$seen{ refaddr($_) }++ } Chalk::IR::Graph::program_nodes($r);
    }
    $_->mark_intervals_analysed for grep { $_->operation eq 'Return' } @nodes;
    # (inputs before their users, roughly: program_nodes walks back from the Return)
    my $whole = _iv_whole(@nodes);
    my @vals = reverse grep { _iv_modelled( $_, $whole ) } @nodes;
    my %modelled = map { ( refaddr($_) => 1 ) } @vals;
    my $st = { iv => {}, modelled => \%modelled, whole => $whole, guard => {}, body => {} };
    my %moved;
    my $done = 0;
    for my $round ( 1 .. 100 ) {
        my $changed = 0;
        for my $n (@vals) {
            my $new = _iv_transfer( $n, $st );
            my $old = $st->{iv}{ refaddr($n) };
            if ( defined $old && defined $new && _iv_loop_phi($n) && ( $moved{ refaddr($n) } // 0 ) >= 2 ) {
                $new = [ ( defined $new->[0] && defined $old->[0] && $new->[0] >= $old->[0] ) ? $old->[0] : undef,
                         ( defined $new->[1] && defined $old->[1] && $new->[1] <= $old->[1] ) ? $old->[1] : undef ];
            }
            next if _iv_eq( $old, $new );
            $st->{iv}{ refaddr($n) } = $new;
            $moved{ refaddr($n) }++;
            $changed = 1;
        }
        unless ($changed) { $done = 1; last }
    }
    # (no post-fixpoint in its rounds: nothing is proven)
    return unless $done;
    for ( 1 .. 4 ) {
        for my $n (@vals) {
            my $new = _iv_transfer( $n, $st );
            my $old = $st->{iv}{ refaddr($n) };
            $st->{iv}{ refaddr($n) } = $new if defined $new && _iv_within( $new, $old );
        }
    }
    for my $n (@vals) {
        my $iv = $st->{iv}{ refaddr($n) } // next;
        $n->set_int_interval($iv);
    }
    return;
}

# _iv_whole(@nodes) -> the refaddr of each whose value is a whole number, or what the arithmetic of whole numbers
# gives past the largest of them (Inf, or NaN of two): what T1 stamps Int, and -- though T1 stamps it Num, since it
# may be Inf -- a + - * % unary minus ++ -- a merge or a coercion of such values. (Each is taken as one until a value
# it is made from is found not to be: a loop's counter is made from itself.)
sub _iv_whole (@nodes) {
    my ( %whole, @maybe );
    for my $n ( grep { blessed($_) && $_->isa('Chalk::IR::Node') } @nodes ) {
        if ( defined _iv_const($n) || $n->stamp_is('Int') ) { $whole{ refaddr($n) } = 1 }    # static type
        elsif ( $n->stamp_is('Num') && $n->operation =~ /\A(?:Add|Subtract|Multiply|Modulo|Negate|Increment|Decrement|Phi|Coerce)\z/ ) {    # static type
            $whole{ refaddr($n) } = 1;
            push @maybe, $n;
        }
    }
    my $more = 1;
    while ($more) {
        $more = 0;
        for my $n (@maybe) {
            next if !$whole{ refaddr($n) } || !grep { !$whole{ refaddr($_) } } _iv_made_from($n);
            delete $whole{ refaddr($n) };
            $more = 1;
        }
    }
    return \%whole;
}

# _iv_made_from($n) -> the values an arithmetic op, a merge or a coercion is made from.
sub _iv_made_from ($n) {
    my @in = grep { blessed($_) } $n->inputs->@*;
    return @in if $n->operation eq 'Phi';
    my $two = $n->operation =~ /\A(?:Add|Subtract|Multiply|Modulo)\z/;
    return $two ? ( $in[0], $in[1] ) : $in[0];
}

# _iv_modelled($n, $whole) -> the analysis has a rule for $n: an integer constant,
# and + - * unary minus ++ -- % a merge a coercion & length count over
# whole numbers.
my %IV_OPS = map { ( $_ => 1 ) } qw(Add Subtract Multiply Negate Increment Decrement Modulo Phi Coerce BitAnd Length Count);
# _under_integer($n) -> $n is arithmetic under `use integer`.
sub _under_integer ($n) { return $n->can('integer') && $n->integer ? 1 : 0 }

sub _iv_modelled ( $n, $whole ) {
    return 0 unless blessed($n) && $n->isa('Chalk::IR::Node');
    return 0 if _under_integer($n);    # (it wraps)
    my $op = $n->operation;
    return defined _iv_const($n) ? 1 : 0 if $op eq 'Constant';
    return 0 unless $IV_OPS{$op} && $whole->{ refaddr($n) };
    return 0 if $op eq 'Phi' && ( $n->memory || $n->inputs->@* < 1 );
    return 1;
}

# _iv_const($n) -> an integer Constant's value, where an IV holds it; else
# undef (one past the IV range bounds nothing: see THE DOMAIN).
sub _iv_const ($n) {
    return undef unless blessed($n) && $n->operation eq 'Constant' && ( $n->const_type // '' ) eq 'integer';
    my $v = $n->value // return undef;
    return decimal_is_iv($v) ? 0 + $v : undef;
}

sub _iv_loop_phi ($n) {
    return $n->operation eq 'Phi' && blessed( $n->region ) && $n->region->operation eq 'Loop';
}

# _iv_of($n, $st) -> $n's interval now: [lo, hi], undef (bottom: none yet)
# for a modelled node not yet reached, [undef, undef] for one not modelled.
sub _iv_of ( $n, $st ) {
    return [ undef, undef ] unless blessed($n) && $st->{modelled}{ refaddr($n) };
    return $st->{iv}{ refaddr($n) };
}

sub _iv_eq ( $x, $y ) {
    return !defined $x && !defined $y unless defined $x && defined $y;
    for my $i ( 0, 1 ) {
        return 0 if defined $x->[$i] != defined $y->[$i];
        return 0 if defined $x->[$i] && $x->[$i] != $y->[$i];
    }
    return 1;
}

# _iv_within($x, $y) -> interval $x lies within $y (undef $y: nothing to lie in).
sub _iv_within ( $x, $y ) {
    return 0 unless defined $x && defined $y;
    return 0 if defined $y->[0] && ( !defined $x->[0] || $x->[0] < $y->[0] );
    return 0 if defined $y->[1] && ( !defined $x->[1] || $x->[1] > $y->[1] );
    return 1;
}

# CHECKED ARITHMETIC on bounds: the exact result where an IV holds it, else
# undef (saturated: see THE DOMAIN); undef in, undef out. Each checks against
# the edge before it computes, so perl's own + - * never leaves the IVs.
sub _iv_add ( $a, $b ) {
    return undef unless defined $a && defined $b;
    return undef if $b > 0 ? $a > IV_MAX - $b : $a < IV_MIN - $b;
    return $a + $b;
}

sub _iv_sub ( $a, $b ) {
    return undef unless defined $a && defined $b;
    return undef if $b > 0 ? $a < IV_MIN + $b : $a > IV_MAX + $b;
    return $a - $b;
}

# (by the operands' sizes: perl's abs of IV_MIN is the UV 2**63, and a
# product of two UVs is exact while a UV holds it, an NV past 2**64 else)
sub _iv_mul ( $a, $b ) {
    return undef unless defined $a && defined $b;
    return 0 if $a == 0 || $b == 0;
    my $size = abs($a) * abs($b);
    return ( $a < 0 ) == ( $b < 0 ) ? ( $size <= IV_MAX ? $size : undef ) : ( $size <= -(IV_MIN) ? 0 - $size : undef );
}

# _iv_corner($x, $xs, $y, $ys) -> a bound product, undef standing for an
# infinity of the sign given: ($v, $sign) pairs. 0 times anything is 0; a
# product past the IV range is an infinity of its sign.
sub _iv_corner ( $x, $xs, $y, $ys ) {
    return [ 0, 0 ] if ( defined $x && $x == 0 ) || ( defined $y && $y == 0 );
    my $sx = defined $x ? ( $x < 0 ? -1 : 1 ) : $xs;
    my $sy = defined $y ? ( $y < 0 ? -1 : 1 ) : $ys;
    return [ _iv_mul( $x, $y ), $sx * $sy ];
}

sub _iv_arith ( $op, $x, $y ) {
    return [ _iv_add( $x->[0], $y->[0] ), _iv_add( $x->[1], $y->[1] ) ] if $op eq 'Add';
    return [ _iv_sub( $x->[0], $y->[1] ), _iv_sub( $x->[1], $y->[0] ) ] if $op eq 'Subtract';
    # Multiply: the four corners, an infinite one by its sign.
    my @c = map { my ( $xv, $xs ) = @$_; map { _iv_corner( $xv, $xs, @$_ ) } [ $y->[0], -1 ], [ $y->[1], 1 ] } [ $x->[0], -1 ], [ $x->[1], 1 ];
    my ( $lo, $hi, $ninf, $pinf );
    for my $c (@c) {
        my ( $v, $s ) = @$c;
        if ( defined $v ) {
            $lo = $v if !defined $lo || $v < $lo;
            $hi = $v if !defined $hi || $v > $hi;
        }
        else { $ninf = 1 if $s < 0; $pinf = 1 if $s > 0 }
    }
    return [ $ninf ? undef : $lo, $pinf ? undef : $hi ];
}

sub _iv_transfer ( $n, $st ) {
    my $op = $n->operation;
    if ( $op eq 'Constant' ) { my $v = _iv_const($n); return [ $v, $v ] }
    if ( $op eq 'Phi' ) {
        my @in = map { _iv_of( $_, $st ) } grep { blessed($_) } $n->inputs->@*;
        @in = grep { defined } @in;
        return undef unless @in;
        my ( $lo, $hi ) = @{ shift @in };
        for my $i (@in) {
            $lo = defined $lo && defined $i->[0] ? ( $i->[0] < $lo ? $i->[0] : $lo ) : undef;
            $hi = defined $hi && defined $i->[1] ? ( $i->[1] > $hi ? $i->[1] : $hi ) : undef;
        }
        # (a loop's accumulator, bounded by the loop's trips: _iv_trip_cap)
        if ( _iv_loop_phi($n) && ( my $cap = _iv_trip_cap( $n, $st ) ) ) {
            $lo = $cap->[0] if !defined $lo || $cap->[0] > $lo;
            $hi = $cap->[1] if !defined $hi || $cap->[1] < $hi;
        }
        return [ $lo, $hi ];
    }
    my @x = map { _iv_operand( $n, $_, $st ) } grep { blessed($_) } $n->inputs->@[ 0 .. ( $op =~ /\A(?:Add|Subtract|Multiply|Modulo|BitAnd)\z/ ? 1 : 0 ) ];
    if ( $op =~ /\A(?:Add|Subtract|Multiply)\z/ ) {
        return undef if grep { !defined } ( $x[0], $x[1] );
        # (Inf times 0 is NaN: a side that may be Inf bounds no product)
        return [ undef, undef ] if $op eq 'Multiply' && grep { !( defined $x[$_][0] && defined $x[$_][1] ) && !$n->inputs->[$_]->stamp_is('Int') } 0, 1;    # static type
        return _iv_arith( $op, $x[0], $x[1] );
    }
    if ( $op eq 'Negate' || $op eq 'Increment' || $op eq 'Decrement' ) {
        my $x = $x[0] // return undef;
        return _iv_arith( 'Subtract', [ 0, 0 ], $x ) if $op eq 'Negate';
        return _iv_arith( 'Add', $x, [ ( $op eq 'Increment' ? 1 : -1 ) x 2 ] );
    }
    if ( $op eq 'Coerce' ) {
        my $in = $n->inputs->[0];
        return [ undef, undef ] unless blessed($in) && $st->{whole}{ refaddr($in) };
        return $x[0];
    }
    if ( $op eq 'Modulo' ) {
        # (pp_modulo: the result's size below the right side's, its sign the right side's)
        my $r = $x[1] // return undef;
        return [ undef, undef ] unless defined $r->[0] && defined $r->[1];
        # (Inf % 3 is NaN)
        return undef if !defined $x[0];
        return [ undef, undef ] unless $n->inputs->[0]->stamp_is('Int') || defined $x[0][0] && defined $x[0][1];    # static type
        return [ 0, $r->[1] - 1 ] if $r->[0] > 0;
        return [ $r->[0] + 1, 0 ] if $r->[1] < 0;
        # (lo <= 0 <= hi: the larger size less one, each side's taken without overflow)
        my $m = -( $r->[0] + 1 ) > $r->[1] - 1 ? -( $r->[0] + 1 ) : $r->[1] - 1;
        return [ -$m, $m ];
    }
    if ( $op eq 'BitAnd' ) {
        # (& with an integer constant not below 0 is on numbers: at most it)
        return [ undef, undef ] if ( $n->can('flavor') ? $n->flavor // '' : '' ) eq 'string';
        my ($c) = grep { defined && $_ >= 0 } map { _iv_const( _iv_uncoerce($_) ) } $n->inputs->@[ 0, 1 ];
        return defined $c ? [ 0, $c ] : [ undef, undef ];
    }
    return [ 0, IV_MAX ] if $op eq 'Length';
    return [ -1, IV_MAX ] if $op eq 'Count';
    return [ undef, undef ];
}

# _iv_step($phi, $st) -> where a loop Phi's back edge is the Phi plus or
# minus one value (an Add, a Subtract, a ++ or a --), that value's interval
# as the body sees it, signed as it moves the Phi; else undef.
sub _iv_step ( $p, $st ) {
    my $v = $p->inputs->[1];
    return undef unless blessed($v) && $st->{modelled}{ refaddr($v) };
    my $op = $v->operation;
    if ( $op eq 'Increment' || $op eq 'Decrement' ) {
        return undef unless blessed( $v->inputs->[0] ) && refaddr( _iv_uncoerce( $v->inputs->[0] ) ) == refaddr($p);
        my $one = $op eq 'Increment' ? 1 : -1;
        return [ $one, $one ];
    }
    return undef unless $op eq 'Add' || $op eq 'Subtract';
    my ( $a, $b ) = $v->inputs->@[ 0, 1 ];
    my $d;
    if    ( blessed($a) && refaddr( _iv_uncoerce($a) ) == refaddr($p) ) { $d = $b }
    elsif ( $op eq 'Add' && blessed($b) && refaddr( _iv_uncoerce($b) ) == refaddr($p) ) { $d = $a }
    else  { return undef }
    my $iv = _iv_operand( $v, $d, $st ) // return undef;
    return undef unless defined $iv->[0] && defined $iv->[1];
    return $iv if $op eq 'Add';
    my $s = _iv_arith( 'Subtract', [ 0, 0 ], $iv );    # (-IV_MIN is past IV_MAX)
    return defined $s->[0] && defined $s->[1] ? $s : undef;
}

# _iv_trip_cap($phi, $st) -> bounds on a loop Phi from the loop's trips, or
# undef. A counter of the loop -- a Phi its test bounds above in the body,
# from a known start, each pass up by at least 1 -- bounds the passes: the
# i-th back edge leaves a counter of at least start + i * step that passed
# the test, so there are at most (bound - start) / step + 1 of them. A Phi
# each pass moves by a value of known interval then stays within its start
# plus that many of them. Kept only where both its bounds are within the IV
# range.
sub _iv_trip_cap ( $p, $st ) {
    my $L = $p->region;
    my $d = _iv_step( $p, $st ) // return undef;
    my $a0 = _iv_of( $p->inputs->[0], $st ) // return undef;
    return undef unless defined $a0->[0] && defined $a0->[1];
    my $trips;
    for my $c ( grep { $_->operation eq 'Phi' && blessed( $_->region ) && refaddr( $_->region ) == refaddr($L) && !$_->memory } ( $L->consumers // [] )->@* ) {
        next unless $st->{modelled}{ refaddr($c) };
        my $g = _iv_guard( $L, $c, $st ) // next;
        next unless defined $g->[1];
        my $k = _iv_step( $c, $st ) // next;
        next unless $k->[0] >= 1;
        my $c0 = _iv_of( $c->inputs->[0], $st ) // next;
        next unless defined $c0->[0];
        my $t = $g->[1] < $c0->[0] ? 0 : _iv_add( _iv_div( _iv_sub( $g->[1], $c0->[0] ) // next, $k->[0] ), 1 ) // next;
        $trips = $t if !defined $trips || $t < $trips;
    }
    return undef unless defined $trips;
    my $cap = [ _iv_add( $a0->[0], _iv_mul( $trips, $d->[0] < 0 ? $d->[0] : 0 ) ), _iv_add( $a0->[1], _iv_mul( $trips, $d->[1] > 0 ? $d->[1] : 0 ) ) ];
    return defined $cap->[0] && defined $cap->[1] ? $cap : undef;
}

# _iv_div($a, $k) -> $a / $k rounded down, for $a >= 0 and $k >= 1: in
# integers, exactly (perl's / goes through an NV past 2**53).
sub _iv_div ( $a, $k ) {
    use integer;
    return $a / $k;
}

sub _iv_uncoerce ($n) {
    $n = $n->inputs->[0] while blessed($n) && $n->operation eq 'Coerce' && blessed( $n->inputs->[0] );
    return $n;
}

# _iv_operand($user, $x, $st) -> $x's interval as $user sees it: a loop's
# Phi, where $user is evaluated only in the loop's body, within its test.
sub _iv_operand ( $user, $x, $st ) {
    my $iv = _iv_of( $x, $st ) // return undef;
    my $p = _iv_uncoerce($x);
    return $iv unless blessed($p) && _iv_loop_phi($p);
    my $L = $p->region;
    my $g = _iv_guard( $L, $p, $st ) // return $iv;
    return $iv unless _iv_in_body( $user, $L, $st );
    my ( $lo, $hi ) = @$iv;
    $lo = $g->[0] if defined $g->[0] && ( !defined $lo || $g->[0] > $lo );
    $hi = $g->[1] if defined $g->[1] && ( !defined $hi || $g->[1] < $hi );
    return [ $lo, $hi ];
}

# _iv_test($Loop) -> the loop's test (wire v2's `loop` profile): the If that
# is the one node following the Loop, whose Proj 1 is a way into the exit
# Region the Loop heads; or undef (a test after effects, or none).
sub _iv_test ($L) {
    my @s = grep { $_->operation !~ /\A(?:Phi|Proj)\z/ } $L->successors;
    return undef unless @s == 1 && $s[0]->operation eq 'If';
    my ($out) = grep { $_->operation eq 'Proj' && $_->index == 1 } $s[0]->successors_by_input;
    return undef unless $out && grep {
        $_->operation eq 'Region' && blessed( $_->head ) && refaddr( $_->head ) == refaddr($L)
    } ( $out->consumers // [] )->@*;
    return $s[0];
}

# _iv_guard($Loop, $phi, $st) -> the bounds the loop's test puts on $phi in
# its body ([lo, hi], either undef), or undef where it puts none: the test
# is the If on the Loop (_iv_test), its condition a numeric comparison
# (perhaps under a not) of $phi with a value of known interval.
my %IV_CMP = ( NumLt => 'lt', NumLe => 'le', NumGt => 'gt', NumGe => 'ge' );
my %IV_FLIP = ( lt => 'gt', le => 'ge', gt => 'lt', ge => 'le' );
my %IV_NOT = ( lt => 'ge', le => 'gt', gt => 'le', ge => 'lt' );
sub _iv_guard ( $L, $p, $st ) {
    my $if = _iv_test($L) // return undef;
    my $t = $if->inputs->[1];
    return undef unless blessed($t);
    my $neg = 0;
    while ( $t->operation eq 'Not' && blessed( $t->inputs->[0] ) ) { $neg = !$neg; $t = $t->inputs->[0] }
    return undef if _under_integer($t);    # (it compares what each truncates to)
    my $c = $IV_CMP{ $t->operation } // return undef;
    $c = $IV_NOT{$c} if $neg;
    my ( $a, $b ) = map { _iv_uncoerce($_) } $t->inputs->@[ 0, 1 ];
    my $other;
    if    ( blessed($a) && refaddr($a) == refaddr($p) ) { $other = $t->inputs->[1] }
    elsif ( blessed($b) && refaddr($b) == refaddr($p) ) { $other = $t->inputs->[0]; $c = $IV_FLIP{$c} }
    else  { return undef }
    # (the other side: a value of known interval, perl's number of it -- an
    # Int, or a Coerce of one)
    my $o = _iv_uncoerce($other);
    return undef unless blessed($o);
    my $known = defined _iv_const($o);
    return undef unless $st->{whole}{ refaddr($o) } || $known;
    my $ov = _iv_of( $o, $st ) // return undef;
    # phi < o: phi <= hi(o) - 1; phi <= o: hi(o); phi > o: lo(o) + 1; phi >= o: lo(o)
    return [ undef, _iv_sub( $ov->[1], 1 ) ] if $c eq 'lt';
    return [ undef, $ov->[1] ] if $c eq 'le';
    return [ _iv_add( $ov->[0], 1 ), undef ] if $c eq 'gt';
    return [ $ov->[0], undef ];
}

# _iv_in_body($n, $Loop, $st) -> $n is evaluated only in the loop's body: each
# node taking its value is a loop Phi's back edge, a node pinned in the body,
# or itself one evaluated only in the body (a cycle through the body is).
sub _iv_in_body ( $n, $L, $st ) {
    my $memo = $st->{body}{ refaddr($L) } //= {};
    my $k = refaddr($n);
    return $memo->{$k} if exists $memo->{$k};
    $memo->{$k} = 1;    # (coinductive: a cycle stays in the body)
    my $ok = 1;
    my %seen;
    for my $c ( grep { blessed($_) && !$seen{ refaddr($_) }++ } ( $n->consumers // [] )->@* ) {
        my @pos = grep { blessed( $c->inputs->[$_] ) && refaddr( $c->inputs->[$_] ) == $k } 0 .. $c->inputs->$#*;
        next unless @pos;
        if ( $c->operation eq 'Phi' && blessed( $c->region ) && refaddr( $c->region ) == refaddr($L) ) {
            $ok = 0 if grep { $_ != 1 } @pos;
        }
        elsif ( $c->can('control_in') && blessed( $c->control_in ) ) {
            $ok = 0 unless _iv_ctl_in_body( $c->control_in, $L );
        }
        elsif ( $c->operation =~ /\A(?:Loop|Region|If|Proj|Return)\z/ ) { $ok = 0 }
        else { $ok = 0 unless _iv_in_body( $c, $L, $st ) }
        last unless $ok;
    }
    return $memo->{$k} = $ok;
}

# _iv_ctl_in_body($ctl, $Loop) -> control $ctl is within the loop's body:
# back up its chain to the body Proj of the loop's test, not to the Loop.
sub _iv_ctl_in_body ( $x, $L ) {
    my $test = _iv_test($L);
    for ( 1 .. 100_000 ) {
        return 0 unless blessed($x);
        my $op = $x->operation;
        return 1 if $op eq 'Proj' && $test && blessed( $x->inputs->[0] ) && refaddr( $x->inputs->[0] ) == refaddr($test) && $x->index == 0;
        return 0 if refaddr($x) == refaddr($L) || $op eq 'Start';
        $x = $op =~ /\A(?:Region|Proj|Loop)\z/ ? $x->inputs->[0] : $x->can('control_in') ? $x->control_in : undef;
    }
    return 0;
}

}

1;
