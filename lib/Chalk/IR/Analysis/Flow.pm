# ABOUTME: Chalk::IR::Analysis::Flow: the type of each value of a program, by one loop over its graphs.
# ABOUTME: Every type starts at None and only grows; when nothing changes any more, they are the answer.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::Grammar::Perl::BuiltinTable ();
use Chalk::Grammar::Perl::CoreTable;
use Chalk::Grammar::Perl::TypeLibrary ();
use Chalk::IR::Analysis;
use Chalk::IR::Analysis::Flow::Type;
use Chalk::IR::Value;

# WHAT IT PROMISES: every value a run of the program has at a node is in the type
# of that node. A rule that must choose takes the wider type, and a node with no
# rule has the widest its place admits. docs/specs/2026-12-29-flow-types-design.md.
#
# EACH RULE IS MONOTONE: more in never gives less out. So the order of the work
# changes nothing, and no rule may ask whether something has not arrived YET.
# NOTHING OUTSIDE MAY READ A TYPE before run has returned: until then it is too narrow.
class Chalk::IR::Analysis::Flow :isa(Chalk::IR::Analysis) {
    field $graphs    :param;
    field $pick      :param = undef;    # which of N waiting nodes is next (a test's: any order gives the same)
    field $uncertain :param = undef;    # a node to know less of (a test's: that narrows nothing)
    field $whole     :param = true;     # is all of the program in the graphs? (A call by name to a sub that is not says no.)

    field @nodes;       # every node of the program, by its number
    field %number;      # refaddr of a node -> its number (@nodes holds the node)
    field @readers;     # by number: the numbers of the nodes whose rules read this one
    field @type;        # by number: its Flow::Type, for a value
    field @reached;     # by number: bits, for a node of control: 1 it is reached, an If's: 1 the arm where the test holds, 2 the other
    # What the program does somewhere, or code out of sight may:
    field $overloads = false;    # a class overloads an operator
    field $blesses   = false;    # a reference is blessed, after it was made
    field $ties      = false;    # a variable is tied: it need not give the same when it is read again

    my $NONE   = Chalk::IR::Analysis::Flow::Type->named('None');
    my $SCALAR = Chalk::IR::Analysis::Flow::Type->named('Scalar');
    my $LIST   = Chalk::IR::Analysis::Flow::Type->named('List');
    my $INT    = Chalk::IR::Analysis::Flow::Type->named('Int');
    my $NUM    = Chalk::IR::Analysis::Flow::Type->named('Num');
    my $INF    = Chalk::IR::Analysis::Flow::Type->named('Inf');
    my $NAN    = Chalk::IR::Analysis::Flow::Type->named('NaN');
    my $STR    = Chalk::IR::Analysis::Flow::Type->named('Str');
    my $ANY_NUMBER = Chalk::IR::Analysis::Flow::Type->named(qw(Num Inf NaN));

    # The rule of each kind of node that is no operator, by its operation.
    my %RULE = (
        Constant     => '_constant',
        Phi          => '_phi',
        TernaryExpr  => '_choice',
        And          => '_and',
        Or           => '_or',
        DefinedOr    => '_defined_or',
        Coerce       => '_coerce',
        UnaryPlus    => '_same',
        Call         => '_call',
        ArrayLiteral => '_makes',
        HashLiteral  => '_makes',
        AnonSub      => '_makes',
        Interpolate  => '_makes',
        Defined      => '_makes',
        Exists       => '_makes',
        Count        => '_makes',
    );
    my %MAKES = (
        ArrayLiteral => 'ArrayRef', HashLiteral => 'HashRef', AnonSub => 'CodeRef', Interpolate => 'Str',
        Defined      => 'Boolean',  Exists      => 'Boolean', Count   => 'Int',
    );
    $MAKES{$_} = Chalk::IR::Analysis::Flow::Type->named( $MAKES{$_} ) for keys %MAKES;
    my %BLESSED = map {; $_ . 'Ref' => Chalk::IR::Analysis::Flow::Type->named("Blessed[Ref[$_]]") } qw(Array Hash Code);

    # run(\%graphs) -> the analysis, finished.
    sub run ( $class, $graphs, %with ) {
        my $self = $class->new( graphs => $graphs, %with );
        $self->_number_nodes;
        $self->_find_readers;
        $self->_solve;
        return $self;
    }

    # nodes -> every node that has a type.
    method nodes () { return grep { $_ isa Chalk::IR::Value } @nodes }

    # type_of($node) -> its Flow::Type.
    method type_of ($node) { return $type[ $number{ refaddr($node) } // die "no node of this program\n" ] }

    # is_reached($node) -> does any run get to this node of control, or operation?
    method is_reached ($node) { return $self->_on($node) }

    # joined(@nodes) -> the type of a value of any of them.
    method joined (@of) {
        my $all = $NONE;
        $all = $all->join( $self->type_of($_) ) for @of;
        return $all;
    }

    # can_be_less_certain -> the nodes a test may name as `uncertain`: constants, and tests of an If.
    method can_be_less_certain () { return grep { $_->operation eq 'Constant' || $_->operation eq 'If' } @nodes }

    method _number_nodes () {
        for my $name ( sort keys $graphs->%* ) {
            my $graph = $graphs->{$name} // next;
            # (from its Return backwards: turned round, what a node reads comes before it)
            for my $node ( reverse $graph->component ) {
                next if exists $number{ refaddr($node) };
                $number{ refaddr($node) } = scalar @nodes;
                push @nodes, $node;
            }
            my $mop = $graph->mop // next;
            for my $c ( $mop->classes ) {
                my %of = $c->overloads;
                $overloads = true if %of;
            }
        }
        for my $call ( grep { $_->operation eq 'Call' } @nodes ) {
            $whole   = false if ( $call->dispatch_kind // '' ) eq 'direct' && !$call->xs && !$graphs->{ $call->name };
            $blesses = true  if $call->blesses;
            $ties    = true  if $call->is_tie_builtin;
        }
        $overloads = $blesses = true if !$whole;
        return;
    }

    # What a rule reads: a node's inputs, the control it stands on, and a Phi's region with the ways into it.
    method _find_readers () {
        @readers = map { [] } @nodes;
        for my $i ( 0 .. $#nodes ) {
            my $node = $nodes[$i];
            my @read = ( $node->inputs->@*, $node->control_in );
            # (each way in, too: a region already reached does not change when one more is)
            push @read, $node->region, $node->region->inputs->@* if $node->operation eq 'Phi';
            for my $of (@read) {
                next unless blessed($of);
                my $j = $number{ refaddr($of) } // die 'a node of no graph is read: ' . $of->operation . "\n";
                push $readers[$j]->@*, $i;
            }
            $type[$i]    = $NONE if $node isa Chalk::IR::Value;
            $reached[$i] = 0;
        }
        return;
    }

    method _solve () {
        my @todo    = 0 .. $#nodes;
        my @waiting = map { true } @nodes;
        while (@todo) {
            my $i;
            if ($pick) {
                my $k = $pick->( scalar @todo );
                $i = $todo[$k];
                my $last = pop @todo;
                $todo[$k] = $last if $k < @todo;
            }
            else { $i = shift @todo }
            $waiting[$i] = false;
            next unless $self->_look($i);
            for my $j ( $readers[$i]->@* ) {
                next if $waiting[$j];
                $waiting[$j] = true;
                push @todo, $j;
            }
        }
        return;
    }

    # _look($i) -> true where its rule adds something to node $i.
    method _look ($i) {
        my $node  = $nodes[$i];
        my $added = false;
        my $r     = $self->_reach($node) | $reached[$i];
        if ( $r != $reached[$i] ) {
            $reached[$i] = $r;
            $added = true;
        }
        my $was = $type[$i];
        return $added if !$was || !$r;
        my $type = $was->join( $self->_rule($node) );
        return $added if $type == $was;
        $type[$i] = $type;
        return true;
    }

    # --- CONTROL -------------------------------------------------------------

    # _on($node, $bit) -> is it reached, or an If's arm?
    method _on ( $node, $bit = 1 ) { return $reached[ $number{ refaddr($node) } // die "no node of this program\n" ] & $bit ? true : false }

    # _goes_on($node) -> does control go on after it to what stands on it? Not after a die,
    # nor from an operation that gives nothing at all: it never comes back.
    method _goes_on ($node) {
        return false if $node->operation eq 'Unwind' || !$self->_on($node);
        return $node isa Chalk::IR::Value ? !$self->_never_returns($node) : true;
    }
    method _never_returns ($node) { return $node->operation eq 'Call' && $self->type_of($node)->is_none }

    # _reach($node) -> the bits of @reached it has now.
    method _reach ($node) {
        my $op = $node->operation;
        if ( $op eq 'Region' || $op eq 'Loop' ) {
            for my $way ( $node->inputs->@* ) { return 1 if blessed($way) && $self->_goes_on($way) }
            return 0;
        }
        if ( $op eq 'If' ) {
            my ( $before, $test ) = $node->inputs->@*;
            return 0 unless $self->_goes_on($before);
            return 3 if $uncertain && $uncertain == $node || !$test;
            return $self->_arms($test);
        }
        if ( $op eq 'Proj' ) {
            my $of = $node->inputs->[0];
            return $of->operation eq 'If' ? $self->_on( $of, $node->index == 0 ? 1 : 2 ) ? 1 : 0 : $self->_on($of) ? 1 : 0;
        }
        # (the way out of an operation that dies: it was reached)
        return $self->_on( $node->inputs->[0] ) ? 1 : 0 if $op eq 'Exc';
        my $before = $node->control_in;
        return !$before || $self->_goes_on($before) ? 1 : 0;
    }

    # _arms($test) -> 1 where its value may be true, 2 where it may be false, 3 for both.
    method _arms ($test) {
        # (a test of an effect, as a list assign's: how many it assigned)
        return $self->_on($test) ? 3 : 0 unless $test isa Chalk::IR::Value;
        my $type = $self->type_of($test);
        return 1 * !$type->if_true->is_none + 2 * !$type->if_false->is_none unless $test->operation eq 'Constant' && !( $uncertain && $uncertain == $test );
        return 0 if $type->is_none;
        return $test->value ? 1 : 2;
    }

    # --- VALUES --------------------------------------------------------------

    # _rule($node) -> the type its rule gives for what it reads now.
    method _rule ($node) {
        return $self->_widest($node) if $uncertain && $uncertain == $node;
        my $rule = $RULE{ $node->operation };
        return $self->$rule($node) if $rule;
        return $self->_operator( $node, 'infix',  $node->op_str ) if $node isa Chalk::IR::Node::BinOp;
        return $self->_operator( $node, 'prefix', $node->op_str ) if $node isa Chalk::IR::Node::UnaryOp;
        return $self->_widest($node);
    }

    # _widest($node) -> what a value there can be: one, or several where T1 has a list.
    method _widest ($node) {
        my $stamp = $node->stamp;
        return !$stamp || $stamp->is_subtype( Chalk::MOP::Type->named('Scalar') ) ? $SCALAR : $LIST;
    }

    method _input ( $node, $k ) {
        my $in = $node->inputs->[$k];
        return $in isa Chalk::IR::Value ? $self->type_of($in) : $SCALAR;
    }

    method _constant ($node) { return Chalk::IR::Analysis::Flow::Type->literal( $node->const_type // 'string', $node->value ) }
    method _makes ($node) {
        return $LIST if $self->_is_list($node);
        my $made = $MAKES{ $node->operation };
        # (a reference shares its class with every copy of it, those made before the bless too)
        return $blesses && $made->may_be('Ref') ? $made->join( $BLESSED{ $made->text } ) : $made;
    }
    method _is_list ($node)  { return $self->_widest($node) == $LIST }
    method _same ($node)     { return $self->_input( $node, 0 ) }

    # What each way in brings that is reached: a memory Phi has no value.
    method _phi ($node) {
        return $NONE if $node->memory;
        my $all  = $NONE;
        my @ways = $node->region->inputs->@*;
        for my $k ( 0 .. $node->inputs->$#* ) {
            my $way = $ways[$k];
            $all = $all->join( $self->_input( $node, $k ) ) if !blessed($way) || $self->_goes_on($way);
        }
        return $all;
    }

    method _choice ($node) {
        my $arms = $self->_arms( $node->inputs->[0] );
        my $all  = $NONE;
        $all = $all->join( $self->_input( $node, 1 ) ) if $arms & 1;
        $all = $all->join( $self->_input( $node, 2 ) ) if $arms & 2;
        return $all;
    }

    # The left side where it decides, and the right side where that is reached.
    # (A tied variable is read again for its value, which may be another.)
    method _and ($node) {
        my $left = $self->_input( $node, 0 );
        return $left->join( $self->_input( $node, 1 ) ) if $ties;
        return $left->if_true->is_none ? $left->if_false : $left->if_false->join( $self->_input( $node, 1 ) );
    }
    method _or ($node) {
        my $left = $self->_input( $node, 0 );
        return $left->join( $self->_input( $node, 1 ) ) if $ties;
        return $left->if_false->is_none ? $left->if_true : $left->if_true->join( $self->_input( $node, 1 ) );
    }
    method _defined_or ($node) {
        my $left = $self->_input( $node, 0 );
        return $left->join( $self->_input( $node, 1 ) ) if $ties;
        return $left->if_undef->is_none ? $left : $left->if_defined->join( $self->_input( $node, 1 ) );
    }

    method _coerce ($node) {
        my $of = $self->_input( $node, 0 );
        my $to = $node->to_repr;
        return $NONE                                  if $of->is_none;
        return $self->_widest($node)                  if $overloads && $of->may_be('Blessed[Ref]');
        return $of->as_number                         if $to eq 'Num';
        return $of->as_string                         if $to eq 'Str';
        return $INT                                   if $to eq 'Int';
        return $self->_widest($node);
    }

    # --- OPERATORS AND BUILTINS: CORE.tpm says what each gives ----------------

    method _operator ( $node, $fixity, $op ) {
        my @operands = map { $self->_input( $node, $_ ) } 0 .. $node->inputs->$#*;
        for my $of (@operands) { return $NONE if $of->is_none }
        if ($overloads) {
            for my $of (@operands) { return $self->_widest($node) if $of->may_be('Blessed[Ref]') }
        }
        my $declared = Chalk::Grammar::Perl::CoreTable::declared( $op, $fixity );
        if ( !$declared ) {    # (a builtin that is a node of its own, as length is)
            $fixity   = 'named';
            $declared = Chalk::Grammar::Perl::CoreTable::declared($op) // return $self->_widest($node);
        }
        return $LIST if $self->_is_list($node);
        my $gives = Chalk::Grammar::Perl::TypeLibrary::gives( $op, $fixity );
        my $one   = $self->_declared($declared);
        # (`|` and its kin of text give text; without the bitwise feature, perl looks at the operands)
        if ( $node->can('flavor') && ( $node->flavor // '' ) ne 'numeric' ) { return $node->flavor ? $STR : $one->join($STR) }
        if ( my $apart = $gives->{for} ) {
            my ( $these, $give ) = map { Chalk::IR::Analysis::Flow::Type->named( $_->@* ) } $apart->@*;
            my $of = $operands[0];
            return $NONE->join( $of->may_be( split /\|/, $these->text ) ? $give : $NONE )->join( $these->holds($of) ? $NONE : $one );
        }
        my $takes = $declared->[0]{params} // [];
        return $one unless @$takes && !grep { $_->{type} && $_->{type}[0] !~ /\A(?:Num|Int)\z/ && !$gives->%* } @$takes;
        return $one unless $gives->%* || $one->may_be('Num') && !$one->may_be('False');
        return $INT if $node->can('integer') && $node->integer && !$gives->{step};
        return $self->_arithmetic( $gives, $one, \@operands );
    }

    # _declared(\@declarations) -> what one value of it is: the declarations for a list are left out.
    method _declared ($declared) {
        my $all;
        for my $d ( $declared->@* ) {
            # (one with no type, as `undef` has none, may give anything: None would say it never comes back)
            my $is = $d->{returns} ? Chalk::IR::Analysis::Flow::Type->declared( $d->{returns} ) : $SCALAR;
            $all = ( $all // $NONE )->join($is) unless $is->may_be('several');
        }
        return $all // $SCALAR;
    }

    # What an operator on numbers gives, for each pair of the kinds its operands are read as.
    method _arithmetic ( $gives, $one, $operands ) {
        my @read = map { $_->as_number } $operands->@*;
        push @read, $INT if $gives->{step};
        my $inf  = $gives->{inf} ? Chalk::IR::Analysis::Flow::Type->named( $gives->{inf}->@* ) : $ANY_NUMBER;
        my $some = $NONE;

        my ( $finite, $whole, $infinite ) = ( true, true, 0 );
        for my $of (@read) {
            $finite = false if !$of->may_be('Num');
            $whole  = false if !$of->may_be('Int');
            $infinite++ if $of->may_be('Inf');
            $some = $some->join( $gives->{inf} ? $NAN : $ANY_NUMBER ) if $of->may_be('NaN');
            $some = $some->join($inf) if $of->may_be('Inf');
        }
        $some = $some->join( Chalk::IR::Analysis::Flow::Type->named( $gives->{infs}->@* ) ) if $gives->{infs} && $infinite == @read;
        if ( $finite || !$gives->%* ) {
            # (a Num that is no Int gives a Num; and Ints alone an Int)
            my $fraction = grep { $_->holds($NUM) } @read;
            $some = $some->join($one) if $fraction || !$gives->{whole};
            $some = $some->join( $self->_as_whole($one) ) if $gives->{whole} && $whole;
        }
        if ( $gives->{keeps_text} ) {
            for my $of ( $operands->@* ) { $some = $some->join($STR) if $of->may_be('(str)', 'DualVar') }
        }
        return $some;
    }

    # _as_whole($type) -> it with Int in place of Num.
    method _as_whole ($type) { return $type->may_be('Num') ? $INT->join( $type->may_be('Inf') ? $INF : $NONE )->join( $type->may_be('NaN') ? $NAN : $NONE ) : $type }

    method _call ($node) {
        return $self->_widest($node) if !$node->is_builtin;
        my $declared = Chalk::Grammar::Perl::CoreTable::declared( $node->name ) // return $self->_widest($node);
        for my $k ( 0 .. $node->inputs->$#* ) { return $NONE if $self->_input( $node, $k )->is_none }
        my $is = $self->_declared($declared);
        return $LIST if !$is->is_none && $self->_is_list($node);
        return Chalk::Grammar::Perl::BuiltinTable::fact( $node->name, 'may_be_undef' ) ? $is->join( Chalk::IR::Analysis::Flow::Type->named('Undef') ) : $is;
    }
}

1;
