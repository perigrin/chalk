# ABOUTME: Chalk::IR::Transform::Pi: where a test proves something of a value, what reads the value in an arm of
# ABOUTME: the test reads a Pi of it, and so does what reads memory there. Flow then finds what the Pi has.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class', 'recursion';

use Chalk::Grammar::Perl::TypeLibrary ();
use Chalk::IR::ControlTree;
use Chalk::IR::Node::Pi;
use Chalk::IR::NodeFactory;

# WHERE A USE STANDS decides which arm it is in. One by a node of the control chain, by a merge or by a branch has
# its place there. A node that floats is only wanted where its uses are: at the deepest point above them all.
# A node that is wanted both in an arm and out of it keeps the value itself, which is right and only wider.
# shortcut: such a node is not made twice, once for each; do that if types are too wide for it.
class Chalk::IR::Transform::Pi :isa(Chalk::IR::ControlTree) {
    field $nodes   :param;
    field $factory :param;
    field %is_here;    # refaddr -> it is a node of this graph
    field $start;
    field $first;      # the memory that the sub starts with
    field %late;       # refaddr of a node that floats -> the deepest point above its uses
    field %at_point;   # refaddr of a point -> the memory just after it
    field %proved;     # refaddr of a value -> [arm, Pi], ...: the same of what reads the value itself
    field %newer;      # refaddr of a memory -> [arm, Pi], ...: those that stand for it, an inner one after an outer

    # run(\%graphs) -> them, with their Pis.
    sub run ( $class, $graphs ) {
        my $factory = Chalk::IR::NodeFactory->new;
        for my $name ( sort keys $graphs->%* ) {
            my $graph = $graphs->{$name} // next;
            $class->new( nodes => [ $graph->component ], factory => $factory )->_mark;
        }
        return $graphs;
    }

    # finish(\%graphs) -> them, with no Pi: what reads one reads its value, and the memory that it stood for. (Each
    # value has its type by then, and a Pi is no more than its value to a target.)
    sub finish ( $class, $graphs ) {
        for my $graph ( grep { defined } values $graphs->%* ) {
            my @nodes = $graph->component;
            for my $pi ( grep { $_->operation eq 'Pi' } @nodes ) {
                my $value  = _tested($pi);
                my $memory = $pi->mem_in;
                $memory = $memory->mem_in while blessed($memory) && $memory->operation eq 'Pi';
                my %seen;
                # (a copy: the loop takes some of them away)
                my @users = $pi->consumers->@*;
                for my $user ( grep { blessed($_) && !$seen{ refaddr($_) }++ && $_->operation ne 'Pi' } @users ) {
                    if ( blessed( $user->mem_in ) && refaddr( $user->mem_in ) == refaddr($pi) ) { $user->set_mem_in($memory) }
                    my $in     = $user->inputs;
                    my $merges = $user->operation eq 'Phi' && $user->memory;
                    for my $i ( grep { blessed( $in->[$_] ) && refaddr( $in->[$_] ) == refaddr($pi) } 0 .. $in->$#* ) {
                        $user->rewire_input( $i, $merges ? $memory : $value );
                    }
                }
            }
            for my $node ( grep { $_->operation ne 'Pi' } @nodes ) {
                my @gone = grep { blessed($_) && $_->operation eq 'Pi' } $node->consumers->@*;
                $node->remove_consumer($_) for @gone;
            }
        }
        return $graphs;
    }

    method _mark () {
        for my $n ( $nodes->@* ) {
            my $op = $n->operation;
            $is_here{ refaddr($n) } = true;
            $start = $n if $op eq 'Start';
            $first = $n if $op eq 'MemStart';
        }
        return if !$start;
        # (an outer test before those in its arms: they then test what it left)
        my @proof = map { [ $self->depth($_), $_ ] } grep { $self->_is_arm($_) || $self->_shown_by($_) } $nodes->@*;
        for my $by ( sort { $a->[0] <=> $b->[0] } @proof ) {
            my $at = $by->[1];
            my $shown = $self->_shown_by($at);
            my $facts = $shown ? [$shown] : $self->_facts( $at->inputs->[0]->inputs->[1], $at->index == 0 );
            for my $fact ( $facts->@* ) { $self->_in_arm( $at, $fact ) }
        }
        my %seen;
        for my $choice ( grep { $_->_is_choice } $nodes->@* ) {
            my $above = $self->_choices_above($choice);
            for my $outer ( $above->@* ) { $self->_in_choice( $outer, \%seen ) }
        }
        return;
    }

    # --- WHAT A TEST PROVES ---------------------------------------------------

    # _facts($test, $holds) -> [ { of, test, holds, against }, ... ] where its value is true, or false.
    method _facts ( $test, $holds ) {
        my $op = $test->operation;
        my @in = $test->inputs->@*;
        return $self->_facts( $in[0], !$holds ) if $op eq 'Not';
        return $self->_facts( $in[0], $holds )  if $op eq 'Coerce' && $test->to_repr eq 'Boolean';
        my @fact = { of => $test, test => 'true', holds => $holds, against => undef };
        # (a list assignment in a test counts the list: that of a match has values if it matched)
        if ( $op eq 'TernaryExpr' && !grep { $_->operation ne 'Constant' } $in[1], $in[2] ) {
            my ( $then, $else ) = map { $_->value ? true : false } $in[1], $in[2];
            push @fact, $self->_facts( $in[0], $then ? $holds : !$holds )->@* if $then != $else;
            return \@fact;
        }
        push @fact, { of => $in[0], test => 'true', holds => $holds, against => undef } if $op eq 'Count' && $in[0]->operation eq 'RegexMatch';
        if ( $op eq 'And' && $holds || $op eq 'Or' && !$holds ) {
            push @fact, $self->_facts( $_, $holds )->@* for @in;
            return \@fact;
        }
        if ( $op eq 'Phi' && !$test->memory && $test->region->operation eq 'Region' ) {
            push @fact, $self->_facts_of_way( $test, $holds )->@*;
            return \@fact;
        }
        if ( $op eq 'Assign' && !defined $test->targets ) { push @fact, { of => $in[1], test => 'true', holds => $holds, against => undef } }
        if ( $op eq 'StrEq' || $op eq 'StrNe' ) {
            my ( $asked, $name ) = $in[0]->operation eq 'Constant' ? reverse @in : @in;
            $asked = $asked->inputs->[0] if $asked->operation eq 'Coerce';
            my $does = $self->_asks($asked);
            push @fact, { of => $asked->inputs->[0], test => "$does eq", holds => $op eq 'StrEq' ? $holds : !$holds, against => $name } if $does && $name->operation eq 'Constant';
        }
        # (a text that such a pattern matched is a number's; one that it did not match may be another number's)
        if ( $op eq 'RegexMatch' && $holds && Chalk::Grammar::Perl::TypeLibrary::is_number_pattern( $test->pattern, $test->flags ) ) {
            my $text = $in[0]->operation eq 'Coerce' ? $in[0]->inputs->[0] : $in[0];
            push @fact, { of => $text, test => 'looks_like_number', holds => true, against => undef } if $text isa Chalk::IR::Value;
        }
        my $does = $self->_asks($test) // return \@fact;
        my $of   = $in[0];
        # (`defined blessed $x`: it holds for an object of a class named 0 too)
        if ( $does eq 'defined' && ( $self->_asks($of) // '' ) eq 'blessed' ) {
            push @fact, { of => $of, test => 'defined', holds => $holds, against => undef };
            ( $does, $of ) = ( 'defined blessed', $of->inputs->[0] );
        }
        push @fact, { of => $of, test => $does, holds => $holds, against => $in[1] };
        return \@fact;
    }
    # _facts_of_way($phi, $holds) -> `$x && $x->m` is a merge where the call stands in an arm: if only one way there can
    # have brought such a value, what it proves and what is so on that way.
    method _facts_of_way ( $phi, $holds ) {
        my $region = $phi->region;
        my $above  = $self->idom($region);
        my @left;
        for my $k ( 0 .. $phi->inputs->$#* ) {
            my $value = $phi->inputs->[$k];
            my $p     = $region->inputs->[$k];
            return [] if !( $value isa Chalk::IR::Value ) || !blessed($p);
            my @so;
            while ( refaddr($p) != refaddr($above) ) {
                push @so, $self->_facts( $p->inputs->[0]->inputs->[1], $p->index == 0 )->@* if $self->_is_arm($p);
                $p = $self->idom($p) // return [];
            }
            next if grep { refaddr( _tested( $_->{of} ) ) == refaddr( _tested($value) ) && $_->{test} eq 'true' && !!$_->{holds} ne !!$holds } @so;
            # (`eval { ...; 1 }` gives 1 or undef)
            next if $value->operation eq 'Constant' && $value->const_type =~ /\A(?:undef|integer|boolean)\z/ && ( $value->value ? true : false ) ne !!$holds;
            push @left, [ $value, \@so, $k ];
        }
        return [] if @left != 1;
        my ( $value, $so, $k ) = $left[0]->@*;
        push $so->@*, $self->_facts( $value, $holds )->@*;
        push $so->@*, { of => $phi, test => 'came by', holds => true, against => undef, way => $k } if $region->memory_phis;
        return $so;
    }
    # _is_arm($proj) -> is it one of a branch that tests a value?
    method _is_arm ($n) { return $n->operation eq 'Proj' && $n->inputs->[0]->operation eq 'If' && $n->inputs->[0]->inputs->[1] isa Chalk::IR::Value }
    # _shown_by($node) -> what an operation that came back proves, as perl dies where its operand does not fit; or undef.
    # Everything that every way there passes it is an arm of it.
    # shortcut: an element read through a reference is not one, as it may make what it leads to; nor does a method call
    # say which classes have the method. Do both if types are too wide for it.
    my %LEADS_TO = ( '@' => 'an array', '%' => 'a hash', '$' => 'a scalar' );
    method _shown_by ($n) {
        return if !( $n isa Chalk::IR::Value ) || !blessed( $n->control_in ) || !( $n->inputs->[0] isa Chalk::IR::Value );
        my $op = $n->operation;
        my $shows;
        if ( $op eq 'PostfixDeref' ) { $shows = $n->strict ? $LEADS_TO{ $n->sigil } : undef }
        elsif ( $op eq 'Call' ) {
            my $kind = $n->dispatch_kind // '';
            my $name = $n->inputs->[1];
            $shows = 'defined blessed' if $n->blesses;
            $shows = 'has methods' if $kind eq 'method' && $n->has_receiver || $kind eq 'dynamic_method' && $name isa Chalk::IR::Value && $name->operation eq 'Constant';
            $shows = 'is called' if $kind eq 'indirect';
        }
        return $shows ? { of => $n->inputs->[0], test => $shows, holds => true, against => undef } : undef;
    }

    # _asks($node) -> the name of the test of its first operand that it is, or undef.
    method _asks ($node) {
        my $does = Chalk::Grammar::Perl::TypeLibrary::proves( $node->operation eq 'Call' ? $node->name // '' : $node->operation ) // return;
        return if $node->operation eq 'Call' && ( $node->dispatch_kind // '' ) ne $does->{by};
        return $node->inputs->[0] isa Chalk::IR::Value ? $does->{test} : undef;
    }

    # --- AN ARM OF CONTROL ----------------------------------------------------

    method _in_arm ( $arm, $fact ) {
        my $value = _tested( $fact->{of} );
        if ( $value->operation eq 'RegexMatch' && $fact->{test} eq 'true' && $fact->{holds} ) {
            for my $given ( $self->_given_to($value)->@* ) { $self->_in_arm( $arm, $given ) }
        }
        my $of    = $value;
        # (it says of memory which way control came, and nothing of the value)
        my $came  = $fact->{test} eq 'came by';
        for my $by ( ( $proved{ refaddr($value) } // [] )->@* ) {
            my ( $its, $pi ) = $by->@*;
            next if !$self->dominates( $its, $arm );
            return if $pi->operation eq 'Pi' && $pi->test eq $fact->{test} && !defined $fact->{against} && !!$pi->holds eq !!$fact->{holds} && !$self->_is_kept($value);
            $of = $pi;
        }
        return if $fact->{test} ne 'given' && !$self->_is_one_value($of);
        $self->_groups_within( $of, sub ( $user, $i ) { $self->_is_within( $arm, $self->_place_of_use( $user, $i ) ) }, $arm );
        my @use = $came ? () : grep { my ( $user, $i ) = $_->@*; $self->_is_within( $arm, $self->_place_of_use( $user, $i ) ) } $self->_uses($of)->@*;
        my $m   = $self->_memory_there($arm);
        my @mem = $came || $self->_is_kept($of) ? grep { my ( $user, $i ) = $_->@*; $self->_is_within( $arm, $self->_place_of_use( $user, $i ) ) } $self->_memory_uses($m)->@* : ();
        return if !@use && !@mem;
        my $pi = $self->_pi( { $fact->%*, of => $of }, $arm );
        push $proved{ refaddr($value) }->@*, [ $arm, $pi ] if !$came;
        for my $u (@use) { my ( $user, $i ) = $u->@*; $user->rewire_input( $i, $pi ) }
        return if !@mem;
        $pi->set_mem_in($m);
        $pi->set_mem_out(true);
        for my $u (@mem) {
            my ( $user, $i ) = $u->@*;
            if ( defined $i ) { $user->rewire_input( $i, $pi ) }
            else              { $user->set_mem_in($pi) }
        }
        push $newer{ refaddr( $self->_oldest($m) ) }->@*, [ $arm, $pi ];
        return;
    }
    # _given_to($match) -> what is so of each variable of `my ( $x, $y ) = $s =~ /(a)(b)?/` where it matched: the match
    # gives all of its groups or nothing.
    method _given_to ($match) {
        my @facts;
        for my $given ( grep { blessed($_) && $_->operation eq 'Assign' && defined $_->targets && $_->inputs->@* == $_->targets + 1 } $match->consumers->@* ) {
            my @targets = $given->inputs->@*;
            pop @targets;
            # (a list before one takes all that is left)
            for my $target (@targets) {
                last if $target->operation ne 'LexicalAccess' || $target->sigil ne '$';
                push @facts, { of => $target, test => 'given', holds => true, against => undef, given => $given };
            }
        }
        return \@facts;
    }
    method _pi ( $fact, $arm = undef ) {
        my $pi = $factory->make_unique( 'Pi', inputs => [ $fact->{of} ], arm => $arm, test => $fact->{test}, holds => $fact->{holds},
            against => $fact->{against}, given => $fact->{given}, way => $fact->{way} );
        $pi->set_stamp( $fact->{of}->stamp );
        $is_here{ refaddr($pi) } = true;
        return $pi;
    }

    # _groups_within($match, $is_within, $arm): a group that is read in the arm and out of it is another node in it, as
    # `$1` is in `if ( /(a)/ && $1 ne 'b' ) { say $1 }`. What was proved of the one is so of the other there.
    method _groups_within ( $of, $is_within, $arm ) {
        return if _tested($of)->operation ne 'RegexMatch';
        for my $group ( grep { $_->[0]->operation eq 'RegexCapture' } $self->_uses($of)->@* ) {
            my $n    = $group->[0];
            my $uses = $self->_uses($n);
            my @in   = grep { $is_within->( $_->@* ) } $uses->@*;
            next if !@in || @in == $uses->@*;
            my $here = $factory->make_unique( 'RegexCapture', inputs => [$of], n => $n->n );
            $here->set_stamp( $n->stamp );
            $here->set_mem_in( $n->mem_in ) if blessed( $n->mem_in );
            $is_here{ refaddr($here) } = true;
            for my $u (@in) { my ( $user, $i ) = $u->@*; $user->rewire_input( $i, $here ) }
            push $proved{ refaddr($n) }->@*, [ $arm, $here ] if $arm;
        }
        return;
    }

    # _tested($node) -> the value that it is a Pi of, or itself.
    sub _tested ($n) {
        $n = $n->inputs->[0] while $n->operation eq 'Pi';
        return $n;
    }

    # idom($point): where an operation died it did not come back, so that way goes off before it.
    method idom ($p) { return $self->SUPER::idom( $p->operation eq 'Exc' ? $p->inputs->[0] : $p ) }

    # _is_one_value($node) -> is it a scalar, and no place that something is done to?
    method _is_one_value ($n) {
        return true if $n->operation eq 'RegexMatch';    # (one that gives a list too)
        return false if $n->operation eq 'Constant' || $n->stamp_is(qw(Array Hash List));    # static type
        return !( ( $n isa Chalk::IR::Node::Access || $n isa Chalk::IR::Node::CellRead ) && $n->place );
    }
    # _is_kept($node) -> may a variable, an element or a field have the value?
    method _is_kept ($n) {
        return true if $n->operation eq 'Pi' ? $self->_is_kept( $n->inputs->[0] ) : blessed( $n->mem_in ) || $n->operation =~ /\A(?:Parameter|RegexCapture)\z/;
        return grep { blessed($_) && $_->is_memory_version && $_->operation ne 'Call' } $n->consumers->@*;
    }

    # _uses($node) -> [ [user, index], ... ]: each use of its value that a Pi may stand for.
    method _uses ($n) {
        my ( @use, %seen );
        for my $user ( $n->consumers->@* ) {
            next if !blessed($user) || $seen{ refaddr($user) }++;
            my $op = $user->operation;
            # (a target, and what a reference is made to, are places; a branch has its test before its arms)
            next if $op eq 'Exc' || $op eq 'Ref';
            my $from = $op eq 'Assign' ? $user->targets // 1 : $op eq 'EntryWrite' || $op eq 'CellWrite' ? 1 : 0;
            my $in   = $user->inputs;
            push @use, map { [ $user, $_ ] } grep { blessed( $in->[$_] ) && refaddr( $in->[$_] ) == refaddr($n) } $from .. $in->$#*;
        }
        return \@use;
    }
    # _memory_uses($memory) -> [ [user, index of a merge's way, or undef], ... ]
    method _memory_uses ($m) {
        my ( @use, %seen );
        for my $user ( $m->consumers->@* ) {
            next if !blessed($user) || $seen{ refaddr($user) }++;
            if ( $user->operation eq 'Phi' && $user->memory ) {
                my $in = $user->inputs;
                push @use, map { [ $user, $_ ] } grep { blessed( $in->[$_] ) && refaddr( $in->[$_] ) == refaddr($m) } 0 .. $in->$#*;
            }
            elsif ( blessed( $user->mem_in ) && refaddr( $user->mem_in ) == refaddr($m) ) { push @use, [ $user, undef ] }
        }
        return \@use;
    }

    # _place_of_use($user, $i) -> the point that is passed just before $user takes its input $i.
    method _place_of_use ( $user, $i ) {
        return $start if !$is_here{ refaddr($user) };
        my $op = $user->operation;
        return $user->region->inputs->[$i] // $start if $op eq 'Phi' && defined $i;
        return $user->arm // $start if $op eq 'Pi';
        return $self->is_point($user) ? $self->idom($user) // $start : $self->_late($user);
    }
    method _late ($n) {
        my $k = refaddr($n);
        return $late{$k} if $late{$k};
        my $at;
        for my $user ( $n->consumers->@* ) {
            next if !blessed($user) || $user->operation eq 'Exc';
            my $in = $user->inputs;
            for my $i ( grep { blessed( $in->[$_] ) && refaddr( $in->[$_] ) == $k } 0 .. $in->$#* ) {
                my $p = $self->_place_of_use( $user, $i );
                $at = $at ? $self->_meet( $at, $p ) : $p;
            }
        }
        return $late{$k} = $at // $start;
    }
    method _is_within ( $arm, $p ) { return $self->dominates( $arm, $p ) }

    # _memory_there($arm) -> the memory that is current where it begins: a Pi, where an outer arm has one.
    method _memory_there ($arm) {
        my ( $p, @up ) = ($arm);
        my $m;
        while ($p) {
            $m = $at_point{ refaddr($p) };
            if ( !$m && $p->operation =~ /\A(?:Region|Loop)\z/ ) { ($m) = $p->memory_phis }
            elsif ( !$m && $p->is_memory_version ) { $m = $p }
            last if $m;
            push @up, $p;
            $p = $self->idom($p);
        }
        $m //= $first;
        return $start if !$m;
        $at_point{ refaddr($_) } = $m for @up;
        for my $by ( ( $newer{ refaddr($m) } // [] )->@* ) {
            my ( $its, $pi ) = $by->@*;
            $m = $pi if $self->dominates( $its, $arm );
        }
        return $m;
    }
    method _oldest ($m) {
        $m = $m->mem_in while $m->operation eq 'Pi';
        return $m;
    }

    # --- AN ARM OF A CHOICE ---------------------------------------------------
    # It is a value that perl may not make: what only it wants is in the arm.

    # _choices_above($choice) -> [ those that use it, itself after them ]: an outer one is looked at first.
    method _choices_above ($choice) {
        my ( @all, %seen );
        my @look = ($choice);
        while (@look) {
            my $n = pop @look;
            next if $seen{ refaddr($n) }++;
            unshift @all, $n if $n->_is_choice;
            push @look, grep { blessed($_) && $_ isa Chalk::IR::Value && $_->operation ne 'Phi' && !$self->is_point($_) } $n->consumers->@*;
        }
        return \@all;
    }
    method _in_choice ( $choice, $seen ) {
        return if $seen->{ refaddr($choice) }++;
        my $op   = $choice->operation;
        my $test = $choice->inputs->[0];
        return if !( $test isa Chalk::IR::Value );
        if ( $op eq 'TernaryExpr' ) {
            $self->_in_its_arm( $choice, 1, $_ ) for $self->_facts( $test, true )->@*;
            $self->_in_its_arm( $choice, 2, $_ ) for $self->_facts( $test, false )->@*;
            # (`T ? ${ T ? \$x : undef } : ...`, what a foreach is at: the inner one is the reference)
            my %done = ( refaddr($choice) => true );
            for my $other ( grep { blessed($_) && $_->operation eq 'TernaryExpr' } $test->consumers->@* ) {
                next if $done{ refaddr($other) }++ || refaddr( $other->inputs->[0] ) != refaddr($test) || $other->inputs->[1]->operation ne 'Ref';
                $self->_in_its_arm( $choice, 1, { of => $other, test => 'defined', holds => true, against => undef } );
            }
        }
        elsif ( $op eq 'DefinedOr' ) { $self->_in_its_arm( $choice, 1, { of => $test, test => 'defined', holds => false, against => undef } ) }
        else                         { $self->_in_its_arm( $choice, 1, $_ ) for $self->_facts( $test, $op eq 'And' )->@* }
        return;
    }
    # shortcut: what is read there again by another node than the test's keeps its type; B::SoN makes one node of both.
    method _in_its_arm ( $choice, $k, $fact ) {
        my $of = $fact->{of};
        return if !$self->_is_one_value($of);
        my $only = $self->_only_for( $choice, $k );
        my $is_within = sub ( $user, $i ) { $only->{ refaddr($user) } || refaddr($user) == refaddr($choice) && $i == $k };
        $self->_groups_within( $of, $is_within, undef );
        # (a group made for the arm is only for it)
        my @use = grep { my ( $user, $i ) = $_->@*; $is_within->( $user, $i ) || $user->operation eq 'RegexCapture' && !grep { !$is_within->( $_->@* ) } $self->_uses($user)->@* } $self->_uses($of)->@*;
        return if !@use;
        my $pi = $self->_pi($fact);
        for my $u (@use) { my ( $user, $i ) = $u->@*; $user->rewire_input( $i, $pi ) }
        return;
    }
    # _only_for($choice, $k) -> { refaddr => true }: the nodes that nothing wants but that arm.
    method _only_for ( $choice, $k ) {
        my %within;
        my @look = $choice->inputs->[$k];
        while (@look) {
            my $n = pop @look;
            next if !( $n isa Chalk::IR::Value ) || $within{ refaddr($n) } || $n->operation eq 'Phi' || $self->is_point($n) || $n->is_memory_version;
            my $only = true;
            for my $user ( grep { blessed($_) } $n->consumers->@* ) {
                next if $within{ refaddr($user) };
                my $in = $user->inputs;
                $only = false if refaddr($user) != refaddr($choice) || grep { $_ != $k && blessed( $in->[$_] ) && refaddr( $in->[$_] ) == refaddr($n) } 0 .. $in->$#*;
            }
            next if !$only;
            $within{ refaddr($n) } = true;
            push @look, $n->inputs->@*;
        }
        return \%within;
    }
}
