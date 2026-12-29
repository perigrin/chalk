# ABOUTME: A constant regex as its own graph: the matcher sub (subject in, match
# ABOUTME: offsets out) compiled from the pattern into Sea-of-Nodes wire -- a state machine.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::Regex::Parse;

# The graph builder: its state is the graph being made (nodes, constants, the
# variables' current values, the matcher's program). matcher and translit
# (functions, as callers use them) each make one and build with it.
class Chalk::Regex::Graph {
    field %state;   # shortcut: the builder's 31 keys in one hash, as the blessed hash held them; named fields when it is split up

sub matcher ( $pattern, $flags, $flavor = 'scalar', %o ) { return Chalk::Regex::Graph->new->_matcher( $pattern, $flags, $flavor, %o ) }
sub translit ( $from, $to, $flags ) { return Chalk::Regex::Graph->new->_translit( $from, $to, $flags ) }

# REGEXES ARE GRAPHS (perigrin, 2026-11-11). A constant regex is not run by a
# regex engine: each pattern is compiled, here, into the graph of its own sub
#
#     sub ($s) { ...; return $found ? [start, end, g1s, g1e, ...] : undef }
#
# built of what any Perl sub is built of -- substr, string compares, loops,
# ifs, an array -- so a backend lowers it like any other sub (T2 calls it where
# the match is). The graph is written as B::SoN wire (nodes by index), so the
# one loader reads it as it reads a program's subs.
#
# HOW: the pattern's tree (Chalk::Regex::Parse) becomes a small program --
#   set S        the character at pos is in S: pos+1, else fail
#   split A B    go on at A; on failure come back to B (perl's order: A first)
#   jmp A
#   save K       slot K = pos (captures: 2g, 2g+1; progress marks after them)
#   check K      fail if pos == slot K (a loop body that matched nothing)
#   assert KIND  ^ $ \A \z \Z \b \B (and /m's ^ $)
#   look I ... lookend I    a lookaround, its body run where it stands
#   match
# -- and the program is compiled, instruction by instruction, into ONE graph:
#
#     while (found < 0 && start <= last) {
#         pc = 0; pos = start; slots = -1; run = 1
#         while (run) {
#             (pc's instruction, by a tree of ifs on pc) -- sets pc, pos, fail
#             if (fail) { pop the backtrack stack to the next choice, or run = 0 }
#         }
#         start++
#     }
#
# The backtrack stack is an array of pairs: (pc, pos) a choice to come back
# to; (-1-K, old) slot K's value to restore; (-1-NSLOTS-I, pos) lookaround I's
# barrier. The choices are made in perl's order, so the first match found is
# perl's. Characters are substr($s, pos, 1) compared as strings: perl's
# character semantics; every position read is within 0..length.
#
# matcher($pattern, $flags) -> { nodes => [...], start => 0, returns => [i], ngroups => N }
# Dies GAP for a construct it does not build (never a silent wrong match).
my $MAX_COPIES = 64;    # {n,m}: a body copied m times; past this, refused

# FLAVORS -- one graph per pattern and use:
#   scalar  [start, end, g1s, g1e, ...] or undef        a match's truth, its captures
#   list    an array ref: the groups (undef where one took no part), or (1)
#           with none; empty where it does not match    a match in list context
#   all     an array ref: each match's groups, or each whole match with none  m//g in list context
#           %o: from => 1, its first from pos() (arguments from, noempty as gscalar's)
#   gscalar as scalar, from a position: arguments (subject, from, noempty) --
#           where pos() is (undef: 0) and where an empty match may not be;
#           \G matches at from                          m//g in scalar context
#   split   an array ref: the fields (and groups), by perl's split rules;
#           a second argument, the limit; %o: awk => 1 for split ' '
#   subst   [the new string, how many were replaced]     s/// (/g: each match)
#           %o: replacement => its text ($1.. in it), or computed => 1 (a
#           second argument, made by the program)
method _matcher ( $pattern, $flags, $flavor = 'scalar', %o ) {
    ( $pattern, $flags ) = ( '\\s+', '' ) if $o{awk};             # split ' ': fields between whitespace
    $flags .= 'm' if $flavor eq 'split' && $pattern eq '^';        # split /^/ is /^/m
    my $p = Chalk::Regex::Parse::parse( $pattern, $flags );
    die "Chalk::Regex::Graph: no flavor $flavor" unless $flavor =~ /\A(?:scalar|gscalar|list|all|subst|split)\z/;
    %state = ( n => [], const => {}, var => {}, stamp => {}, uniq => 0, prog => [], looks => [], nslots => 2 + 2 * $p->{ngroups} );
    $state{ascii} = _any_ascii( $p->{tree}, $o{bytes} );
    $state{u}     = $p->{flags}{u};
    $state{ng}    = $p->{ngroups};
    # A CODE BLOCK RUNS AS OFTEN AS PERL'S OPTIMIZER TRIES A START THAT REACHES IT:
    # in an all-literal pattern that is once, on the hit (perl finds the whole
    # text first). The bodies are arguments (code values), called in order there.
    if ( $state{ncode} = $p->{ncode} // 0 ) {
        die "GAP: a regex code block in a pattern that is not all literal -- how often it runs is perl's optimizer's\n"
            unless _all_literal( $p->{tree} ) && !grep { $p->{flags}{$_} } qw(i m s x);
        die "GAP: a regex code block in a match that is not one in scalar context\n" unless $flavor eq 'scalar';
        # (each body is an argument: a matcher made without them -- a qr value's,
        # a pattern a qr is interpolated into -- would never run them)
        die "GAP: a regex code block whose body is not given to its matcher (a qr value, an interpolated pattern)\n"
            unless ( $o{codes} // 0 ) == $state{ncode};
    }
    $self->emit_prog( $p->{tree} );
    push $state{prog}->@*, ['match'];
    $state{flavor} = $flavor;
    $state{awk}    = $o{awk} ? 1 : 0;
    $state{nrlit}  = $o{rlits} // 0;    # literals known at run time: arguments after the others
    $state{global} = ( $flags // '' ) =~ /g/ ? 1 : 0;
    $state{from}   = $flavor eq 'all' && $o{from} ? 1 : 0;   # (all: from pos(), as gscalar)
    $state{segs} = $o{percall} ? [ { kind => 'call' } ] : $o{computed} ? [ { kind => 'val' } ] : replacement( $o{replacement} // '', $p->{ngroups} ) if $flavor eq 'subst';
    $self->build($p);
    $self->prune;
    return { nodes => $state{n}, start => 0, returns => [ $state{ret} ], ngroups => $p->{ngroups} };
}

# translit($from, $to, $flags) -> the wire of tr/FROM/TO/'s graph: a sub of
# the subject giving [the new string, how many characters it matched]; each
# character looked up in FROM (the first place it is), TO's in its place (TO's
# last past its end; FROM's own with TO empty; under /d nothing, either way).
# /c /s die GAP.
method _translit ( $from, $to, $flags ) {
    die "GAP: tr///$1 is not lowered\n" if ( $flags // '' ) =~ /([cs])/;
    my @f = _tr_chars($from);
    my @t = _tr_chars($to);
    my $delete = ( $flags // '' ) =~ /d/;
    @t = @f unless @t || $delete;
    push @t, ( $delete ? '' : $t[-1] ) x ( @f - @t ) if @t < @f;
    my %seen;
    my @map = grep { !$seen{ $_->[0] }++ } map { [ $f[$_], $t[$_] ] } 0 .. $#f;
    %state = ( n => [], const => {}, var => {}, stamp => {} );
    $self->start;
    $state{s}   = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => 's' }, stamp => 'Str' );
    $self->node( 'Assign', in => [ $state{s}, $self->node( 'ArgsSource', stamp => 'Array' ) ], f => { targets => 1, record => 1 }, stamp => 'List' );
    $state{len} = $self->node( 'Length', in => [ $state{s} ], stamp => 'Int' );
    $self->set( acc => $self->str_(''), 'Str' );
    $self->set( count => $self->int_(0) );
    $self->set( i => $self->int_(0) );
    $self->while_( sub () { $self->lt_( $self->get('i'), $state{len} ) }, sub () {
        my $c = $self->char( $self->get('i') );
        $self->set( out => $c, 'Str' );
        my $chain;
        $chain = sub ($k) {
            return if $k > $#map;
            $self->if_( $self->op2( 'StrEq', $c, $self->str_( $map[$k][0] ) ),
                sub () { $self->set( out => $self->str_( $map[$k][1] ) ); $self->set( count => $self->add( $self->get('count'), $self->int_(1) ) ) },
                sub () { $chain->( $k + 1 ) } );
        };
        $chain->(0);
        $self->set( acc => $self->cat( $self->get('acc'), $self->get('out') ) );
        $self->set( i => $self->add( $self->get('i'), $self->int_(1) ) );
        delete $state{var}{out};
    } );
    my $a = $self->stmt( 'ArrayLiteral', in => [ $self->get('acc'), $self->get('count') ], stamp => 'ArrayRef' );
    $self->ret( $a );
    $self->prune;
    return { nodes => $state{n}, start => 0, returns => [ $state{ret} ] };
}

# _tr_chars($spec) -> its characters: ranges (a-z) expanded, escapes read.
sub _tr_chars ($spec) {
    my @c = split //, $spec // '';
    my @out;
    for ( my $i = 0; $i <= $#c; $i++ ) {
        my $ch = $c[$i];
        if ( $ch eq '\\' && $i < $#c ) {
            my $e = $c[ ++$i ];
            $ch = { n => "\n", t => "\t", r => "\r", f => "\f", e => "\e", a => "\a", 0 => "\0" }->{$e} // ( $e =~ /[A-Za-z0-9]/ ? die "GAP: tr escape \\$e is not lowered\n" : $e );
        }
        if ( ( $c[ $i + 1 ] // '' ) eq '-' && $i + 2 <= $#c ) {
            my $hi = $c[ $i + 2 ];
            die "GAP: tr range ending in an escape is not lowered\n" if $hi eq '\\';
            die "invalid tr range $ch-$hi\n" if ord $hi < ord $ch;
            push @out, map { chr } ord($ch) .. ord($hi);
            $i += 2;
            next;
        }
        push @out, $ch;
    }
    die "GAP: a tr character past ASCII is not lowered\n" if grep { ord > 127 } @out;
    return @out;
}

# _any_ascii($node, $bytes) -> a set or assertion here means what perl's
# Unicode rules say past ASCII, which T2 does not have: /i, posix -- and
# \d \w \s \b unless every string is bytes (then theirs in 0x80..0xFF: hi).
sub _any_ascii ( $n, $bytes = 0 ) {
    return 1 if $n->{ascii} || !$bytes && ( $n->{uni} || $n->{t} eq 'assert' && $n->{kind} =~ /\A[bB]\z/ );
    return scalar grep { _any_ascii( $_, $bytes ) } ( +($n->{items} // [])->@*, +($n->{alts} // [])->@*, $n->{body} // () );
}

# --- the program -------------------------------------------------------------

method here () { return scalar $state{prog}->@* }
method ins ( @i ) { push $state{prog}->@*, [@i]; return $state{prog}->$#* }

method emit_prog ( $n ) {
    my $t = $n->{t};
    if ( $t eq 'seq' ) { $self->emit_prog($_) for $n->{items}->@*; return }
    if ( $t eq 'set' )    { $self->ins( 'set', $n ); return }
    if ( $t eq 'rlit' )   { $self->ins( 'rlit', $n->{k} ); return }
    return if $t eq 'code';    # (zero-width: called on the hit -- accept)
    if ( $t eq 'assert' ) {
        $state{uses_G} = 1 if $n->{kind} eq 'G';
        $self->ins( 'assert', $n->{kind} );
        return;
    }
    if ( $t eq 'group' ) {
        $self->ins( 'save', 2 * $n->{cap} ) if defined $n->{cap};
        $self->emit_prog( $n->{body} );
        $self->ins( 'save', 2 * $n->{cap} + 1 ) if defined $n->{cap};
        return;
    }
    if ( $t eq 'alt' ) {
        my @jumps;
        my @alts = $n->{alts}->@*;
        for my $i ( 0 .. $#alts ) {
            if ( $i < $#alts ) {
                my $sp = $self->ins( 'split', undef, undef );
                $state{prog}[$sp][1] = $self->here;
                $self->emit_prog( $alts[$i] );
                push @jumps, $self->ins( 'jmp', undef );
                $state{prog}[$sp][2] = $self->here;
            }
            else { $self->emit_prog( $alts[$i] ) }
        }
        $state{prog}[$_][1] = $self->here for @jumps;
        return;
    }
    if ( $t eq 'quant' ) {
        my ( $min, $max, $greedy, $body ) = $n->@{qw(min max greedy body)};
        die "GAP: a quantifier of more than $MAX_COPIES copies is not lowered as a graph\n"
            if $min > $MAX_COPIES || ( defined $max && $max > $MAX_COPIES );
        $self->emit_prog($body) for 1 .. $min;
        if ( !defined $max ) {
            # L: split B E; B: [save mark] body [check mark]; jmp L; E:
            my $empty = _may_be_empty($body);
            my $mark  = $empty ? $state{nslots}++ : undef;
            my $L     = $self->ins( 'split', undef, undef );
            my $B     = $self->here;
            $self->ins( 'save', $mark ) if $empty;
            $self->emit_prog($body);
            $self->ins( 'check', $mark ) if $empty;
            $self->ins( 'jmp', $L );
            my $E = $self->here;
            $state{prog}[$L]->@[ 1, 2 ] = $greedy ? ( $B, $E ) : ( $E, $B );
            return;
        }
        # up to max-min more, each optional: split B E; B: body; split B2 E; ...
        my @splits;
        for ( 1 .. $max - $min ) {
            push @splits, $self->ins( 'split', undef, undef );
            $state{prog}[ $splits[-1] ][1] = $self->here;
            $self->emit_prog($body);
        }
        my $E = $self->here;
        for my $sp (@splits) {
            my $B = $state{prog}[$sp][1];
            $state{prog}[$sp]->@[ 1, 2 ] = $greedy ? ( $B, $E ) : ( $E, $B );
        }
        return;
    }
    if ( $t eq 'look' ) {
        die "GAP: a capture inside a negative lookaround is not lowered as a graph\n" if $n->{neg} && _has_group( $n->{body} );
        push $state{looks}->@*, { neg => $n->{neg}, ahead => $n->{ahead}, width => $n->{width} };
        my $id = $state{looks}->$#*;
        $self->ins( 'look', $id );
        $self->emit_prog( $n->{body} );
        $self->ins( 'lookend', $id );
        $state{looks}[$id]{after} = $self->here;
        return;
    }
    die "GAP: a regex node $t is not lowered as a graph\n";
}

# _all_literal($tree): one string and code blocks, groups unquantified -- a
# pattern perl's optimizer finds whole before running any block.
sub _all_literal ($n) {
    my $t = $n->{t};
    return 1 if $t eq 'code';
    return !$n->{neg} && $n->{ranges}->@* == 1 && $n->{ranges}[0][0] == $n->{ranges}[0][1] if $t eq 'set';
    return !grep { !_all_literal($_) } $n->{items}->@* if $t eq 'seq';
    return _all_literal( $n->{body} ) if $t eq 'group';
    return 0;
}

sub _may_be_empty ($n) {
    my $t = $n->{t};
    return 0 if $t eq 'set';
    return 1 if $t eq 'rlit';
    return 1 if $t eq 'assert' || $t eq 'look';
    return !grep { !_may_be_empty($_) } $n->{items}->@* if $t eq 'seq';
    return scalar grep { _may_be_empty($_) } $n->{alts}->@* if $t eq 'alt';
    return _may_be_empty( $n->{body} ) if $t eq 'group';
    return $n->{min} == 0 || _may_be_empty( $n->{body} ) if $t eq 'quant';
    return 1;
}
sub _has_group ($n) {
    return 1 if $n->{t} eq 'group' && defined $n->{cap};
    return scalar grep { _has_group($_) } ( +($n->{items} // [])->@*, +($n->{alts} // [])->@*, $n->{body} // () );
}

# --- the wire, a node at a time ---------------------------------------------

method node ( $op, %a ) {
    my $n = { id => scalar $state{n}->@*, op => $op, inputs => $a{in} // [] };
    $n->{fields}     = $a{f}     if $a{f};
    $n->{control_in} = $a{ctl}   if defined $a{ctl};
    $n->{mem_in}     = $a{mem}   if defined $a{mem};
    $n->{mem_out}    = 1          if $a{mem_out};
    $n->{head}       = $a{head}  if defined $a{head};
    $n->{stamp}      = Chalk::MOP::Type->named( $a{stamp} ) if $a{stamp};
    push $state{n}->@*, $n;
    return $n->{id};
}
# stmt(...): a node on the control chain, which goes on from it. A call there
# (push, pop, exit, a replacement's code) is a memory version (wire v2): it
# follows the memory before it, and is the memory after it.
method stmt ( $op, %a ) {
    my $call = $op eq 'Call';
    $state{ctl} = $self->node( $op, %a, ctl => $state{ctl}, ( $call ? ( mem => $state{mem}, mem_out => 1 ) : () ) );
    $state{mem} = $state{ctl} if $call;
    return $state{ctl};
}
# start(): the graph's Start, and its memory's, MemStart.
method start () {
    $state{ctl} = $self->node('Start');
    $state{mem} = $self->node('MemStart');
}
# ret($value): the Return, at the memory where it stands.
method ret ( $v ) { return $state{ret} = $self->node( 'Return', in => [$v], ctl => $state{ctl}, mem => $state{mem} ) }

method int_ ( $v ) {
    return $state{const}{"i$v"} //= $self->node( 'Constant', f => { const_type => 'integer', value => "$v" }, stamp => 'Int' );
}
method str_ ( $v ) {
    return $state{const}{"s$v"} //= $self->node( 'Constant', f => { const_type => 'string', value => $v }, stamp => 'Str' );
}
method undef_ () { return $state{const}{u} //= $self->node( 'Constant', f => { const_type => 'undef', value => '' }, stamp => 'Undef' ) }

method op2  ( $op, $a, $b, $stamp = 'Boolean' ) { return $self->node( $op, in => [ $a, $b ], stamp => $stamp ) }
method add  ( $a, $b ) { return $self->op2( 'Add', $a, $b, 'Int' ) }
method sub_ ( $a, $b ) { return $self->op2( 'Subtract', $a, $b, 'Int' ) }
method and_ ( @c )     { my $x = shift @c; $x = $self->op2( 'And', $x, $_ ) for @c; return $x }
method or_  ( @c )     { my $x = shift @c; $x = $self->op2( 'Or', $x, $_ ) for @c; return $x }
method not_ ( $x )     { return $self->node( 'Not', in => [$x], stamp => 'Boolean' ) }
method eq_  ( $a, $b ) { return $self->op2( 'NumEq', $a, $b ) }
method lt_  ( $a, $b ) { return $self->op2( 'NumLt', $a, $b ) }
method char ( $pos ) {
    return $self->node( 'Call', in => [ $state{s}, $pos, $self->int_(1) ],
        f => { dispatch_kind => 'builtin', name => 'substr', param_names => [] }, stamp => 'Str' );
}

# --- variables (SSA: a name's current node; merges make phis) ----------------

method set ( $name, $v, $stamp = 'Int' ) { $state{var}{$name} = $v; $state{stamp}{$name} //= $stamp }
method get ( $name ) { return $state{var}{$name} // die "Chalk::Regex::Graph: no variable $name" }

# while_(cond_cb, body_cb): a loop; its condition is the node cond_cb makes
# (fresh, a value), its test an If on the Loop (wire v2's `loop` profile: the
# Loop is [entry, back], back the control the body ends at). A variable live
# at entry has a phi.
method while_ ( $cond_cb, $body_cb ) {
    my $L = $self->node( 'Loop', in => [ $state{ctl} ], f => { bound => 'each' } );
    my %entry = $state{var}->%*;
    my %phi;
    for my $v ( sort keys %entry ) {
        $phi{$v} = $self->node( 'Phi', in => [ $entry{$v}, undef ], f => { region => $L }, stamp => $state{stamp}{$v} );
        $state{var}{$v} = $phi{$v};
    }
    # MEMORY is one more variable: the header's memory Phi (a pass's pushes
    # and pops come round to it); pruned with the others where none moved it.
    my $mphi = $state{mem} = $self->node( 'Phi', in => [ $state{mem}, undef ], f => { region => $L, memory => 1 } );
    my $c = $cond_cb->();
    die "Chalk::Regex::Graph: a loop condition already placed" if defined $state{n}[$c]{control_in};
    die "Chalk::Regex::Graph: a loop condition that is a call" if $state{n}[$c]{op} eq 'Call';
    my $I = $self->node( 'If', in => [ $L, $c ], ctl => $L );
    $state{ctl} = $self->node( 'Proj', in => [$I], f => { index => 0 } );
    $body_cb->();
    $state{n}[$L]{inputs}[1] = $state{ctl};
    $state{n}[ $phi{$_} ]{inputs}[1] = $state{var}{$_} // $phi{$_} for keys %phi;
    $state{n}[$mphi]{inputs}[1] = $state{mem};
    my $exit = $self->node( 'Proj', in => [$I], f => { index => 1 } );
    $state{ctl} = $self->node( 'Region', in => [$exit], head => $L );
    $state{mem} = $mphi;
    $state{var} = { map { ( $_ => $phi{$_} ) } keys %entry };   # (after it: the header's)
}

# if_(cond, then_cb, else_cb?): arms meet at a Region; a variable the arms
# leave differently gets a phi there.
method if_ ( $cond, $then_cb, $else_cb = undef ) {
    my $I = $self->node( 'If', in => [ $state{ctl}, $cond ], ctl => $state{ctl} );
    my %before = $state{var}->%*;
    my @end;
    my $mem = $state{mem};
    my @mem_end;
    for my $arm ( [ 0, $then_cb ], [ 1, $else_cb ] ) {
        $state{var} = {%before};
        $state{mem} = $mem;
        my $pj = $state{ctl} = $self->node( 'Proj', in => [$I], f => { index => $arm->[0] } );
        $arm->[1]->() if $arm->[1];
        push @end, [ $pj, $state{ctl}, { $state{var}->%* } ];
        push @mem_end, $state{mem};
    }
    my $R = $state{ctl} = $self->node( 'Region', in => [ map { $_->[1] } @end ], head => $I );
    $state{var} = {};
    for my $v ( sort keys %before ) {
        my ( $t, $e ) = map { $_->[2]{$v} } @end;
        $state{var}{$v} = $t == $e ? $t
          : $self->node( 'Phi', in => [ $t, $e ], f => { region => $R, predecessors => [ map { $_->[0] } @end ] }, stamp => $state{stamp}{$v} );
    }
    # MEMORY: where the arms leave it differently, a memory Phi merges it.
    $state{mem} = $mem_end[0] == $mem_end[1] ? $mem_end[0]
      : $self->node( 'Phi', in => [@mem_end], f => { region => $R, predecessors => [ map { $_->[0] } @end ], memory => 1 } );
}

# switch_(var, lo, hi, cb): cb->(k) for the value k (lo..hi) var holds, by a
# tree of ifs (its depth the log of the cases).
method switch_ ( $var, $lo, $hi, $cb ) {
    return $cb->($lo) if $lo == $hi;
    my $mid = int( ( $lo + $hi + 1 ) / 2 );
    $self->if_( $self->lt_( $self->get($var), $self->int_($mid) ), sub () { $self->switch_( $var, $lo, $mid - 1, $cb ) }, sub () { $self->switch_( $var, $mid, $hi, $cb ) } );
}

# --- the stack ----------------------------------------------------------------

method push_ ( $code, $val ) {
    $self->stmt( 'Call', in => [ $state{stack}, $code, $val ], f => { dispatch_kind => 'builtin', name => 'push', param_names => [] }, stamp => 'Int' );
}
method pop_ () {
    return $self->stmt( 'Call', in => [ $state{stack} ], f => { dispatch_kind => 'builtin', name => 'pop', param_names => [] }, stamp => 'Scalar' );
}
method depth () { return $self->node( 'Count', in => [ $state{stack} ], stamp => 'Int' ) }

# --- the matcher ---------------------------------------------------------------

method build ( $p ) {
    $self->start;
    $state{s}   = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => 's' }, stamp => 'Str' );
    my @params = ( $state{s} );
    push @params, $state{limit} = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => 'limit' }, stamp => 'Int' ) if $state{flavor} eq 'split';
    if ( $state{flavor} eq 'gscalar' || $state{from} ) {
        push @params, $state{pfrom} = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => 'from' }, stamp => 'Scalar' ),
                      $state{pnoempty} = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => 'noempty' }, stamp => 'Scalar' );
    }
    push @params, $state{rv} = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => 'rv' }, stamp => 'Scalar' )
        if $state{segs} && grep { $_->{kind} =~ /\A(?:val|call)\z/ } $state{segs}->@*;
    push @params, map { $state{rlit}[$_] = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => "lit$_" }, stamp => 'Str' ) } 0 .. $state{nrlit} - 1;
    push @params, map { $state{code}[$_] = $self->node( 'LexicalAccess', f => { sigil => '$', symbol => "code$_" }, stamp => 'Scalar' ) } 0 .. $state{ncode} - 1;
    $self->node( 'Assign', in => [ @params, $self->node( 'ArgsSource', stamp => 'Array' ) ], f => { targets => scalar @params, record => 1 }, stamp => 'List' );
    $state{len}   = $self->node( 'Length', in => [ $state{s} ], stamp => 'Int' );
    $state{stack} = $self->node( 'ArrayLiteral', f => { symbol => 'stack' }, stamp => 'Array' );
    $self->ascii_only if $state{ascii};
    # A ^ OR \A FIRST (no /m): a match starts at 0 only.
    my $first = $p->{tree}{t} eq 'seq' ? $p->{tree}{items}[0] : $p->{tree};
    $state{last} = $first && $first->{t} eq 'assert' && $first->{kind} =~ /\A(?:bol|A)\z/ ? $self->int_(0) : $state{len};
    $self->set( "r$_" => $self->int_(-1) ) for 0 .. 1 + 2 * $state{ng};
    $self->set( found => $self->int_(-1) );
    my $f = $state{flavor};
    die "GAP: \\G in a match not in scalar context with /g\n" if $state{uses_G} && $f !~ /\A(?:gscalar|all)\z/;
    if ( $f eq 'scalar' || $f eq 'gscalar' ) {
        if ( $f eq 'gscalar' ) {
            # (pos() undef: from 0; no empty match to avoid: -1)
            $self->set( gf => $self->int_(0) );
            $self->set( gz => $self->int_(-1) );
            $self->if_( $self->node( 'Defined', in => [ $state{pfrom} ], stamp => 'Boolean' ), sub () { $self->set( gf => $state{pfrom} ) } );
            $self->if_( $self->node( 'Defined', in => [ $state{pnoempty} ], stamp => 'Boolean' ), sub () { $self->set( gz => $state{pnoempty} ) } );
            $self->search( $self->get('gf'), $self->get('gz') );
        }
        else { $self->search( $self->int_(0), $self->int_(-1) ) }
        $self->set( res => $self->undef_, 'Maybe[ArrayRef]' );
        $self->if_( $self->op2( 'NumGe', $self->get('found'), $self->int_(0) ), sub () {
            $self->set( res => $self->stmt( 'ArrayLiteral', in => [ map { $self->get("r$_") } 0 .. 1 + 2 * $state{ng} ], stamp => 'ArrayRef' ) );
        } );
        $self->ret( $self->get('res') );
        return;
    }
    if ( $f eq 'subst' ) { return $self->build_subst }
    if ( $f eq 'split' ) { return $self->build_split }
    $state{out} = $self->node( 'ArrayLiteral', f => { symbol => 'out' }, stamp => 'Array' );
    if ( $f eq 'list' ) {
        $self->search( $self->int_(0), $self->int_(-1) );
        $self->if_( $self->op2( 'NumGe', $self->get('found'), $self->int_(0) ), sub () { $self->push_groups( $state{ng} ? () : $self->int_(1) ) } );
    }
    else {    # all: from where the last match ended; not empty again where it was
        $self->set( from => $self->int_(0) );
        $self->set( noempty => $self->int_(-1) );
        if ( $state{from} ) {   # (the first from pos(): undef, 0)
            $self->if_( $self->node( 'Defined', in => [ $state{pfrom} ], stamp => 'Boolean' ), sub () { $self->set( from => $state{pfrom} ) } );
            $self->if_( $self->node( 'Defined', in => [ $state{pnoempty} ], stamp => 'Boolean' ), sub () { $self->set( noempty => $state{pnoempty} ) } );
        }
        $self->set( done => $self->int_(0) );
        $self->while_( sub () { $self->eq_( $self->get('done'), $self->int_(0) ) }, sub () {
            $self->search( $self->get('from'), $self->get('noempty') );
            $self->if_( $self->lt_( $self->get('found'), $self->int_(0) ), sub () { $self->set( done => $self->int_(1) ) }, sub () {
                $self->push_groups( $state{ng} ? () : $self->text( $self->get('r0'), $self->get('r1') ) );
                $self->if_( $self->eq_( $self->get('r0'), $self->get('r1') ), sub () { $self->set( noempty => $self->get('r1') ) }, sub () { $self->set( noempty => $self->int_(-1) ) } );
                $self->set( from => $self->get('r1') );
            } );
        } );
    }
    $self->ret( $self->node( 'Ref', in => [ $state{out} ], stamp => 'ArrayRef' ) );
}

# build_subst(): s/// -- the subject copied around each match (each, with
# /g), the replacement in its place; [the new string, how many].
method build_subst () {
    $self->set( acc => $self->str_(''), 'Str' );
    $self->set( last => $self->int_(0) );
    $self->set( count => $self->int_(0) );
    $self->set( from => $self->int_(0) );
    $self->set( noempty => $self->int_(-1) );
    $self->set( done => $self->int_(0) );
    $self->while_( sub () { $self->eq_( $self->get('done'), $self->int_(0) ) }, sub () {
        $self->search( $self->get('from'), $self->get('noempty') );
        $self->if_( $self->lt_( $self->get('found'), $self->int_(0) ), sub () { $self->set( done => $self->int_(1) ) }, sub () {
            $self->set( acc => $self->cat( $self->get('acc'), $self->text( $self->get('last'), $self->get('r0') ) ) );
            for my $seg ( $state{segs}->@* ) {
                if    ( $seg->{kind} eq 'lit' ) { $self->set( acc => $self->cat( $self->get('acc'), $self->str_( $seg->{text} ) ) ) }
                elsif ( $seg->{kind} eq 'val' ) { $self->set( acc => $self->cat( $self->get('acc'), $state{rv} ) ) }
                elsif ( $seg->{kind} eq 'call' ) {
                    # s///e: THIS MATCH'S $& AND $1.. are perl's globals of the
                    # match, so they are stored where the body reads them
                    # (@T2::SubstCaps) and the body called; what it gives goes in.
                    my @caps;
                    for my $k ( 0 .. $state{ng} ) {
                        $self->set( "cap$k" => $self->undef_, 'Maybe[Str]' );
                        $self->if_( $self->op2( 'NumGe', $self->get( 'r' . 2 * $k ), $self->int_(0) ),
                            sub () { $self->set( "cap$k" => $self->text( $self->get( 'r' . 2 * $k ), $self->get( 'r' . ( 2 * $k + 1 ) ) ) ) } );
                        push @caps, $self->get("cap$k");
                    }
                    my $lit = $self->node( 'ArrayLiteral', in => \@caps, stamp => 'Array' );
                    $self->stmt( 'EntryWrite', in => [ $self->node( 'EntryDef', f => { package => 'T2', sigil => '@', symbol => 'SubstCaps' }, stamp => 'Array' ), $lit ] );
                    my $v = $self->stmt( 'Call', in => [ $state{rv} ], f => { dispatch_kind => 'indirect', name => '', param_names => [] }, stamp => 'Scalar' );
                    $self->set( acc => $self->cat( $self->get('acc'), $v ) );
                    delete $state{var}{"cap$_"} for 0 .. $state{ng};
                }
                else {    # $N: its text, "" where it took no part
                    my $k = $seg->{n};
                    $self->set( gv => $self->str_(''), 'Str' );
                    $self->if_( $self->op2( 'NumGe', $self->get( 'r' . 2 * $k ), $self->int_(0) ),
                        sub () { $self->set( gv => $self->text( $self->get( 'r' . 2 * $k ), $self->get( 'r' . ( 2 * $k + 1 ) ) ) ) } );
                    $self->set( acc => $self->cat( $self->get('acc'), $self->get('gv') ) );
                    delete $state{var}{gv};
                }
            }
            $self->set( last => $self->get('r1') );
            $self->set( count => $self->add( $self->get('count'), $self->int_(1) ) );
            $self->if_( $self->eq_( $self->get('r0'), $self->get('r1') ), sub () { $self->set( noempty => $self->get('r1') ) }, sub () { $self->set( noempty => $self->int_(-1) ) } );
            $self->set( from => $self->get('r1') );
            $self->set( done => $self->int_(1) ) unless $state{global};
        } );
    } );
    $self->set( acc => $self->cat( $self->get('acc'), $self->text( $self->get('last'), $state{len} ) ) );
    my $a = $self->stmt( 'ArrayLiteral', in => [ $self->get('acc'), $self->get('count') ], stamp => 'ArrayRef' );
    $self->ret( $a );
}
method cat ( $a, $b ) { return $self->op2( 'Concat', $a, $b, 'Str' ) }

# build_split(): perl's split -- a field before each match (and its groups,
# undef where one took no part), the rest after the last; no empty match where
# a field starts or at the end; a positive LIMIT caps the fields, 0 drops the
# empty ones at the end; ' ' (awk) skips leading whitespace. "" gives none.
method build_split () {
    $state{out} = $self->node( 'ArrayLiteral', f => { symbol => 'out' }, stamp => 'Array' );
    my $push = sub ($v) { $self->stmt( 'Call', in => [ $state{out}, $v ], f => { dispatch_kind => 'builtin', name => 'push', param_names => [] }, stamp => 'Int' ) };
    $self->if_( $self->lt_( $self->int_(0), $state{len} ), sub () {
        $self->set( last => $self->int_(0) );
        if ( $state{awk} ) {
            $self->while_( sub () { $self->and_( $self->lt_( $self->get('last'), $state{len} ), $self->in_set( { ranges => [ [ 9, 13 ], [ 32, 32 ] ], neg => 0 }, $self->char( $self->get('last') ) ) ) },
                sub () { $self->set( last => $self->add( $self->get('last'), $self->int_(1) ) ) } );
        }
        $self->set( fields => $self->int_(1) );
        $self->set( done => $self->int_(0) );
        $self->while_( sub () { $self->eq_( $self->get('done'), $self->int_(0) ) }, sub () {
            $self->if_( $self->and_( $self->lt_( $self->int_(0), $state{limit} ), $self->op2( 'NumGe', $self->get('fields'), $state{limit} ) ), sub () { $self->set( done => $self->int_(1) ) }, sub () {
                $self->search( $self->get('last'), $self->get('last') );
                # (an empty match at the end splits nothing -- but with a limit
                # it does: `split //, "ab", 5` is a, b and "" -- audit 3, N12)
                $self->if_( $self->or_( $self->lt_( $self->get('found'), $self->int_(0) ), $self->and_( $self->and_( $self->eq_( $self->get('r0'), $self->get('r1') ), $self->eq_( $self->get('r0'), $state{len} ) ), $self->or_( $self->eq_( $state{limit}, $self->int_(0) ), $self->eq_( $self->get('last'), $state{len} ) ) ) ),
                    sub () { $self->set( done => $self->int_(1) ) }, sub () {
                        $push->( $self->text( $self->get('last'), $self->get('r0') ) );
                        for my $k ( 1 .. $state{ng} ) {
                            $self->set( gv => $self->undef_, 'Maybe[Str]' );
                            $self->if_( $self->op2( 'NumGe', $self->get( 'r' . 2 * $k ), $self->int_(0) ), sub () { $self->set( gv => $self->text( $self->get( 'r' . 2 * $k ), $self->get( 'r' . ( 2 * $k + 1 ) ) ) ) } );
                            $push->( $self->get('gv') );
                            delete $state{var}{gv};
                        }
                        $self->set( last => $self->get('r1') );
                        $self->set( fields => $self->add( $self->get('fields'), $self->int_(1) ) );
                    } );
            } );
        } );
        $self->if_( $self->or_( $self->lt_( $self->get('last'), $state{len} ), $self->op2( 'NumNe', $state{limit}, $self->int_(0) ) ), sub () { $push->( $self->text( $self->get('last'), $state{len} ) ) } );
        # LIMIT 0: the empty fields at the end are dropped
        $self->if_( $self->eq_( $state{limit}, $self->int_(0) ), sub () {
            $self->set( trim => $self->int_(1) );
            $self->while_( sub () { $self->and_( $self->eq_( $self->get('trim'), $self->int_(1) ), $self->lt_( $self->int_(0), $self->node( 'Count', in => [ $state{out} ], stamp => 'Int' ) ) ) }, sub () {
                my $x = $self->stmt( 'Call', in => [ $state{out} ], f => { dispatch_kind => 'builtin', name => 'pop', param_names => [] }, stamp => 'Scalar' );
                $self->if_( $self->and_( $self->node( 'Defined', in => [$x], stamp => 'Boolean' ), $self->lt_( $self->int_(0), $self->node( 'Length', in => [$x], stamp => 'Int' ) ) ),
                    sub () { $push->($x); $self->set( trim => $self->int_(0) ) } );
            } );
            delete $state{var}{trim};
        } );
        delete $state{var}{$_} for qw(last fields done);
    } );
    $self->ret( $self->node( 'Ref', in => [ $state{out} ], stamp => 'ArrayRef' ) );
}

# replacement($text, $ngroups) -> [segments]: an s/// replacement's literal
# runs ({lit, text}) and $N references ({cap, n}). The parser has cooked its
# double-quotish escapes; only \$ and punctuation escapes are left.
sub replacement ( $repl, $ngroups ) {
    my ( @segs, $lit ) = ();
    $lit = '';
    my @c = split //, $repl;
    my $flush = sub () { push @segs, { kind => 'lit', text => $lit } if length $lit; $lit = '' };
    for ( my $i = 0; $i <= $#c; $i++ ) {
        my $ch = $c[$i];
        if ( $ch eq '\\' && $i < $#c ) {
            die "GAP: s/// replacement escape \\$c[$i+1] is not lowered\n" if $c[ $i + 1 ] =~ /[A-Za-z0-9]/;
            $lit .= $c[ ++$i ];
            next;
        }
        if ( $ch eq '$' && $i < $#c ) {
            my $n = $c[ $i + 1 ];
            die "GAP: s/// replacement \$$n is not lowered (only \$1..\$9)\n" unless $n =~ /\A[1-9]\z/;
            die "GAP: s/// replacement \$$n$c[$i+2] (a group past 9) is not lowered\n" if ( $c[ $i + 2 ] // '' ) =~ /\A\d\z/;
            die "GAP: s/// replacement \$$n of a pattern of $ngroups group(s)\n" if $n > $ngroups;
            $flush->();
            push @segs, { kind => 'cap', n => 0 + $n };
            $i++;
            next;
        }
        $lit .= $ch;
    }
    $flush->();
    return \@segs;
}

# text($a, $b) -> substr($s, a, b - a)
method text ( $a, $b ) {
    return $self->node( 'Call', in => [ $state{s}, $a, $self->sub_( $b, $a ) ], f => { dispatch_kind => 'builtin', name => 'substr', param_names => [] }, stamp => 'Str' );
}

# push_groups(@instead): push each group's text (undef where it took no
# part) onto the out array -- or, with no groups, @instead.
method push_groups ( @instead ) {
    if ( !$state{ng} ) { $self->stmt( 'Call', in => [ $state{out}, @instead ], f => { dispatch_kind => 'builtin', name => 'push', param_names => [] }, stamp => 'Int' ); return }
    for my $k ( 1 .. $state{ng} ) {
        $self->set( gv => $self->undef_, 'Maybe[Str]' );
        $self->if_( $self->op2( 'NumGe', $self->get("r" . 2 * $k), $self->int_(0) ), sub () { $self->set( gv => $self->text( $self->get( "r" . 2 * $k ), $self->get( "r" . ( 2 * $k + 1 ) ) ) ) } );
        $self->stmt( 'Call', in => [ $state{out}, $self->get('gv') ], f => { dispatch_kind => 'builtin', name => 'push', param_names => [] }, stamp => 'Int' );
        delete $state{var}{gv};
    }
}

# search($from, $noempty): the first match starting at from or after (not an
# empty one at noempty): found = its end, r0.. its offsets; found -1 for none.
method search ( $from, $noempty ) {
    $self->set( found => $self->int_(-1) );
    $self->set( "r$_" => $self->int_(-1) ) for 0 .. 1 + 2 * $state{ng};
    $self->set( start => $from );
    $self->set( noempty_at => $noempty );
    $state{gstart} = $from;    # where \G matches
    $self->while_(
        sub () { $self->and_( $self->lt_( $self->get('found'), $self->int_(0) ), $self->op2( 'NumLe', $self->get('start'), $state{last} ) ) },
        sub () { $self->attempt; $self->set( start => $self->add( $self->get('start'), $self->int_(1) ) ) },
    );
    delete $state{var}{$_} for qw(start noempty_at);
}

# attempt(): run the program from `start`; a match sets found and r0...
method attempt () {
    my $NS = $state{nslots};
    my $last = $state{prog}->$#*;
    $self->set( pc => $self->int_(0) );
    $self->set( pos => $self->get('start') );
    $self->set( run => $self->int_(1) );
    $self->set( "k$_" => $self->int_(-1) ) for 0 .. $NS - 1;
    $self->while_(
        sub () { $self->eq_( $self->get('run'), $self->int_(1) ) },
        sub () {
            $self->set( fail => $self->int_(0) );
            $self->switch_( 'pc', 0, $last, sub ($k) { $self->step($k) } );
            $self->if_( $self->eq_( $self->get('fail'), $self->int_(1) ), sub () { $self->backtrack } );
            delete $state{var}{fail};
        },
    );
    # (the stack is not left with this start's choices: emptied on a match)
    $self->while_( sub () { $self->lt_( $self->int_(0), $self->depth ) }, sub () { $self->pop_ } );
    for ( qw(pc pos run), map {"k$_"} 0 .. $NS - 1 ) { delete $state{var}{$_} }
}

method fail () { $self->set( fail => $self->int_(1) ) }
method next_ ( $k ) { $self->set( pc => $self->int_( $k + 1 ) ) }

# step($k): instruction k.
method step ( $k ) {
    my ( $op, @a ) = $state{prog}[$k]->@*;
    my $pos = $self->get('pos');
    if ( $op eq 'set' ) {
        $self->if_( $self->and_( $self->lt_( $pos, $state{len} ), $self->in_set( $a[0], $self->char($pos) ) ),
            sub () { $self->set( pos => $self->add( $pos, $self->int_(1) ) ); $self->next_($k) }, sub () { $self->fail } );
    }
    elsif ( $op eq 'rlit' ) {
        # a literal known at run time: the subject has it here, character for character
        my $lit = $state{rlit}[ $a[0] ] // die "Chalk::Regex::Graph: no run-time literal $a[0]";
        my $n = $self->node( 'Length', in => [$lit], stamp => 'Int' );
        my $end = $self->add( $pos, $n );
        $self->if_( $self->and_( $self->op2( 'NumLe', $end, $state{len} ),
                           $self->op2( 'StrEq', $self->node( 'Call', in => [ $state{s}, $pos, $n ], f => { dispatch_kind => 'builtin', name => 'substr', param_names => [] }, stamp => 'Str' ), $lit ) ),
            sub () { $self->set( pos => $end ); $self->next_($k) }, sub () { $self->fail } );
    }
    elsif ( $op eq 'split' ) { $self->push_( $self->int_( $a[1] ), $pos ); $self->set( pc => $self->int_( $a[0] ) ) }
    elsif ( $op eq 'jmp' ) { $self->set( pc => $self->int_( $a[0] ) ) }
    elsif ( $op eq 'save' ) {
        $self->push_( $self->int_( -1 - $a[0] ), $self->get("k$a[0]") );
        $self->set( "k$a[0]" => $pos );
        $self->next_($k);
    }
    elsif ( $op eq 'check' ) { $self->if_( $self->eq_( $pos, $self->get("k$a[0]") ), sub () { $self->fail }, sub () { $self->next_($k) } ) }
    elsif ( $op eq 'assert' ) { $self->if_( $self->assertion( $a[0] ), sub () { $self->next_($k) }, sub () { $self->fail } ) }
    elsif ( $op eq 'look' ) {
        my $L = $state{looks}[ $a[0] ];
        my $bar = $self->int_( -1 - $state{nslots} - $a[0] );
        if ( $L->{ahead} ) { $self->push_( $bar, $pos ); $self->next_($k) }
        else {
            # BEHIND: its body from pos - width, which must end where it began
            $self->if_( $self->lt_( $pos, $self->int_( $L->{width} ) ), sub () { $self->fail_look( $a[0] ) }, sub () {
                $self->push_( $bar, $pos );
                $self->set( pos => $self->sub_( $pos, $self->int_( $L->{width} ) ) );
                $self->next_($k);
            } );
        }
    }
    elsif ( $op eq 'lookend' ) {
        my $L = $state{looks}[ $a[0] ];
        my $bar = -1 - $state{nslots} - $a[0];
        # its body matched: back to its barrier (the body's choices dropped),
        # pos where the lookaround stands
        $self->set( c => $self->int_(0) );
        $self->set( v => $self->int_(0) );
        $self->while_( sub () { $self->op2( 'NumNe', $self->get('c'), $self->int_($bar) ) },
            sub () { $self->set( v => $self->pop_, 'Scalar' ); $self->set( c => $self->pop_, 'Scalar' ) } );
        $self->set( pos => $self->get('v') );
        delete $state{var}{$_} for qw(c v);
        $L->{neg} ? $self->fail : $self->set( pc => $self->int_( $L->{after} ) );
    }
    elsif ( $op eq 'match' ) {
        # (m//g: not an empty match where the last one was)
        $self->if_( $self->and_( $self->eq_( $pos, $self->get('start') ), $self->eq_( $pos, $self->get('noempty_at') ) ), sub () { $self->fail }, sub () { $self->accept } );
    }
    else { die "Chalk::Regex::Graph: no instruction $op" }
}

method accept () {
    my $pos = $self->get('pos');
    {
        $self->set( found => $pos );
        $self->set( r0 => $self->get('start') );
        $self->set( r1 => $pos );
        $self->set( "r$_" => $self->get("k$_") ) for 2 .. 1 + 2 * $state{ng};
        $self->set( run => $self->int_(0) );
        $self->stmt( 'Call', in => [$_], f => { dispatch_kind => 'indirect', name => '', param_names => [] }, stamp => 'Unknown' ) for +($state{code} // [])->@*;
    }
}

# a lookbehind that cannot start: as its body failing
method fail_look ( $id ) {
    my $L = $state{looks}[$id];
    $L->{neg} ? $self->set( pc => $self->int_( $L->{after} ) ) : $self->fail;
}

# backtrack(): pop to the latest choice -- restoring slots on the way; a
# lookaround's barrier ends its body's choices -- or, none left, stop.
method backtrack () {
    my $NS = $state{nslots};
    my $nl = scalar $state{looks}->@*;
    $self->while_(
        sub () { $self->and_( $self->eq_( $self->get('fail'), $self->int_(1) ), $self->lt_( $self->int_(0), $self->depth ) ) },
        sub () {
            my $v = $self->pop_;
            my $c = $self->pop_;
            $self->set( c => $c, 'Scalar' );
            $self->if_( $self->op2( 'NumGe', $c, $self->int_(0) ),
                sub () { $self->set( pc => $c ); $self->set( pos => $v ); $self->set( fail => $self->int_(0) ) },
                sub () {
                    $self->if_( $self->op2( 'NumGt', $c, $self->int_( -1 - $NS ) ),
                        sub () { $self->switch_( 'c', -$NS, -1, sub ($j) { $self->set( 'k' . ( -1 - $j ) => $v ) } ) },
                        sub () {
                            return unless $nl;
                            # a lookaround's barrier: its body failed
                            $self->switch_( 'c', -$NS - $nl, -1 - $NS, sub ($j) {
                                my $L = $state{looks}[ -1 - $NS - $j ];
                                if ( $L->{neg} ) { $self->set( pc => $self->int_( $L->{after} ) ); $self->set( pos => $v ); $self->set( fail => $self->int_(0) ) }
                            } );
                        } );
                } );
            delete $state{var}{c};
        },
    );
    $self->if_( $self->eq_( $self->get('fail'), $self->int_(1) ), sub () { $self->set( run => $self->int_(0) ) } );
}

# in_set($set, $char) -> a Boolean: the character is in the set.
method in_set ( $s, $c ) {
    my @in = map {
        my ( $lo, $hi ) = @$_;
        $lo == $hi ? $self->op2( 'StrEq', $c, $self->str_( chr $lo ) )
          : $self->and_( $self->op2( 'StrGe', $c, $self->str_( chr $lo ) ), $self->op2( 'StrLe', $c, $self->str_( chr( $hi > 127 ? 127 : $hi ) ) ) )
    } grep { $_->[0] <= 127 } $s->{ranges}->@*;
    # (A RANGE'S PART PAST ASCII, and A \d \w \s's IN 0x80..0xFF UNDER /u, by its ord)
    my @far = grep { $_->[1] > 127 && !( $_->[0] <= 128 && $_->[1] == 0x10FFFF ) } $s->{ranges}->@*;
    if ( my @hi = ( ( $s->{hi} // [] )->@*, map { [ $_->[0] < 128 ? 128 : $_->[0], $_->[1] ] } @far ) ) {
        my $o = $self->node( 'Call', in => [$c], f => { dispatch_kind => 'builtin', name => 'ord', param_names => [] }, stamp => 'Int' );
        push @in, map { $self->and_( $self->op2( 'NumGe', $o, $self->int_( $_->[0] ) ), $self->op2( 'NumLe', $o, $self->int_( $_->[1] ) ) ) } @hi;
    }
    my $x = @in ? $self->or_(@in) : $self->op2( 'NumLt', $self->int_(1), $self->int_(0) );
    # (a range reaching 0x10FFFF -- `.` under /s -- takes every character past ASCII too)
    $x = $self->or_( $x, $self->op2( 'StrGt', $c, $self->str_("\x7f") ) ) if grep { $_->[0] <= 128 && $_->[1] == 0x10FFFF } $s->{ranges}->@*;
    return $s->{neg} ? $self->and_( $self->op2( 'StrNe', $c, $self->str_('') ), $self->not_($x) ) : $x;
}

# is_word($i) -> a Boolean: position i (which may be -1 or length) holds a
# \w character. Guarded: substr there is not read outside the string.
method is_word ( $i ) {
    $self->set( w => $self->int_(0) );
    $self->if_( $self->and_( $self->op2( 'NumGe', $i, $self->int_(0) ), $self->lt_( $i, $state{len} ) ),
        sub () { $self->if_( $self->in_set( Chalk::Regex::Parse::word_set( $state{u} ), $self->char($i) ), sub () { $self->set( w => $self->int_(1) ) } ) } );
    my $w = $self->get('w');
    delete $state{var}{w};
    return $w;
}

# assertion($kind) -> a Boolean: it holds at pos.
method assertion ( $kind ) {
    my ( $pos, $len ) = ( $self->get('pos'), $state{len} );
    my $nl = sub ($i) { $self->op2( 'StrEq', $self->char($i), $self->str_("\n") ) };
    return $self->eq_( $pos, $self->int_(0) ) if $kind eq 'bol' || $kind eq 'A';
    return $self->eq_( $pos, $state{gstart} ) if $kind eq 'G';
    return $self->eq_( $pos, $len ) if $kind eq 'z';
    if ( $kind eq 'eol' || $kind eq 'Z' ) {
        return $self->or_( $self->eq_( $pos, $len ), $self->and_( $self->eq_( $self->add( $pos, $self->int_(1) ), $len ), $nl->($pos) ) );
    }
    if ( $kind eq 'meol' ) { return $self->or_( $self->eq_( $pos, $len ), $nl->($pos) ) }
    if ( $kind eq 'mbol' ) {
        # pos 0, or after a newline (guarded: substr($s, -1) is the last character)
        $self->set( m => $self->int_(0) );
        $self->if_( $self->eq_( $pos, $self->int_(0) ), sub () { $self->set( m => $self->int_(1) ) },
            sub () { $self->if_( $nl->( $self->sub_( $pos, $self->int_(1) ) ), sub () { $self->set( m => $self->int_(1) ) } ) } );
        my $m = $self->get('m');
        delete $state{var}{m};
        return $self->eq_( $m, $self->int_(1) );
    }
    if ( $kind eq 'b' || $kind eq 'B' ) {
        my $before = $self->is_word( $self->sub_( $pos, $self->int_(1) ) );
        my $after  = $self->is_word($pos);
        return $self->op2( $kind eq 'b' ? 'NumNe' : 'NumEq', $before, $after );
    }
    die "GAP: the assertion $kind is not lowered as a graph\n";
}

# ascii_only(): \d \w \s, /i and posix classes here are ASCII's; perl's rules
# for a character past ASCII are Unicode's. A subject with one STOPS the
# program (a message to STDERR, exit 255) -- never a match perl would not make.
method ascii_only () {
    $self->set( i => $self->int_(0) );
    $self->while_(
        sub () { $self->and_( $self->lt_( $self->get('i'), $state{len} ), $self->op2( 'StrLe', $self->char( $self->get('i') ), $self->str_("\x7f") ) ) },
        sub () { $self->set( i => $self->add( $self->get('i'), $self->int_(1) ) ) },
    );
    $self->if_( $self->lt_( $self->get('i'), $state{len} ), sub () {
        my $p = $self->stmt( 'Print', in => [ $self->node( 'Constant', f => { const_type => 'glob', value => 'STDERR' }, stamp => 'Glob' ),
            $self->str_("T2: a regex's \\d \\w \\s, /i or posix class against a character past ASCII (perl's rules there are Unicode's)\n") ],
            f => { has_filehandle => 1 }, stamp => 'Maybe[Boolean]' );
        $self->stmt( 'Call', in => [ $self->int_(255) ], f => { dispatch_kind => 'builtin', name => 'exit', param_names => [] }, stamp => 'Unknown' );
    } );
    delete $state{var}{i};
}

# --- prune: a phi whose ways in are all one value is that value ---------------

method prune () {
    my $N = $state{n};
    my %to;
    my $find = sub ($x) { $x = $to{$x} while defined $x && defined $to{$x}; $x };
    my $changed = 1;
    while ($changed) {
        $changed = 0;
        for my $n (@$N) {
            next if $n->{op} ne 'Phi' || $to{ $n->{id} };
            my %u = map { ( $_ => 1 ) } grep { $_ != $n->{id} } map { $find->($_) } $n->{inputs}->@*;
            next unless keys %u == 1;
            $to{ $n->{id} } = ( keys %u )[0];
            $changed = 1;
        }
    }
    return unless %to;
    my @keep = grep { !$to{ $_->{id} } } @$N;
    my %new;
    $new{ $keep[$_]{id} } = $_ for 0 .. $#keep;
    my $map = sub ($x) { defined $x ? $new{ $find->($x) } // die "Chalk::Regex::Graph: pruned node $x still used" : undef };
    for my $n (@keep) {
        $n->{inputs} = [ map { $map->($_) } $n->{inputs}->@* ];
        $n->{control_in} = $map->( $n->{control_in} ) if defined $n->{control_in};
        $n->{mem_in} = $map->( $n->{mem_in} ) if defined $n->{mem_in};
        $n->{head} = $map->( $n->{head} ) if defined $n->{head};
        if ( my $f = $n->{fields} ) {
            $f->{region} = $map->( $f->{region} ) if defined $f->{region};
            $f->{predecessors} = [ map { $map->($_) } $f->{predecessors}->@* ] if $f->{predecessors};
        }
    }
    $state{ret} = $map->( $state{ret} );
    $_->{id} = $new{ $_->{id} } for @keep;
    $state{n} = \@keep;
}

}

1;
