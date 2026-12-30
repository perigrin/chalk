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

    # Places, see PLACES below: items of the loop, after the nodes.
    field $now = -1;    # the item whose rule is running
    field @todo;        # the items that wait to be looked at,
    field @waiting;     # ... and whether an item does
    field @source;      # by item: where its value came from
    field $found;       # the source that the rule running has found
    field @job;         # by item past the nodes: its rule, with what it is of
    field @askers;      # by item: those whose rule asked for its type since it grew last
    field @home;        # by number of a node: the name of its graph
    field %place;       # name -> the number of a place
    field @in;          # by place: the array or hash it is an element of,
    field @key;         # ... and its key,
    field @some;        # ... or that this is not known
    field @elements;    # by array or hash: its elements
    field @is_hash;     # by place: a hash, not an array
    field @variable;    # by number of a node: the place it names
    field %located;     # "SUB NAME" -> the place of a `my` that a closure captures; '@NAME' -> of a shared array
    field %makers;      # sub -> the nodes that make closures of it
    field %methods;     # last part of a name -> the subs with it
    field %assigned;    # last part of a name -> the places of the names a sub was given
    field %code_at;     # place -> the name of the sub it is
    field %stored;      # place -> some store names it
    field %counted;     # "ARRAY INDEX": a loop goes on while the index is below the array's count
    field %path;        # the name of a path -> it
    field %called;      # "PATH CALL" -> the item of what the call may do to it
    field %changed;     # "PATH PHI" -> the item that is not None if the path may change on a way there
    field %between;     # by number of a memory Phi: the memory operations on the ways to it
    field @above;       # by number of a memory: the one that every way to it comes by last,
    field @depth;       # ... and how many are above
    field %version;     # "PATH PHI" -> the item that has what the path has there
    field %writes;      # sub -> { place => it may write it }
    field %write_asked; # "SUB PLACE" -> the items that saw it does not, so far
    field %runs_it;     # sub -> { the subs that may run it }
    field %sub_item;    # sub -> an item that is not None if it may run at any time
    field $unknown;     # the place that stands for any
    field @own;         # by place: perl writes it, so two reads need not have the same
    field %made_in;     # "NODE LOOP" -> is it made in the loop?
    field %body;        # loop -> its control nodes

    my ( $OTHERS, $ALWAYS, $STANDS, $BLESSED, $TIED ) = 1 .. 5;    # a place's other items, from its number
    my $MOVED    = 1;                                       # (in %writes: its elements move)
    my $NOT_READ = '';                                      # a sub that is in no graph
    my ( $SAME, $MAY, $GONE ) = 1 .. 3;                     # _effect's answers
    my %AGGREGATE  = map { ( $_ => true ) } qw(ArrayLiteral HashLiteral);
    my %PLACE      = map { ( $_ => true ) } qw(Subscript FieldAccess FieldInit MakeCell CellParam CellRead);
    my %HAS_SOURCE = map { ( $_ => true ) } qw(LexicalAccess EntryDef FieldAccess Subscript PostfixDeref CellRead Assign);
    my %WRITES     = map { ( $_ => true ) } qw(Assign EntryWrite CellWrite FieldInit MakeCell RegexSubst Transliterate Call Delete ElemRestore LocalAlias);

    my $UNDEF  = Chalk::IR::Analysis::Flow::Type->named('Undef');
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
        ReadOnly     => '_same',
        Call         => '_call',
        ArrayLiteral => '_made',
        HashLiteral  => '_made',
        AnonSub      => '_sub_made',
        ListAppend   => '_collected',
        LexicalAccess => '_name',
        EntryDef     => '_name',
        FieldAccess  => '_name',
        CellRead     => '_element_read',
        Subscript    => '_element_read',
        PostfixDeref => '_dereferenced',
        Ref          => '_reference',
        Assign       => '_assigned',
        Interpolate  => '_makes',
        Defined      => '_makes',
        Exists       => '_makes',
        Count        => '_makes',
    );
    my %MAKES = ( Interpolate => 'Str', Defined => 'Boolean', Exists => 'Boolean', Count => 'Int' );
    $MAKES{$_} = Chalk::IR::Analysis::Flow::Type->named( $MAKES{$_} ) for keys %MAKES;

    # run(\%graphs) -> the analysis, finished.
    sub run ( $class, $graphs, %with ) {
        my $self = $class->new( graphs => $graphs, %with );
        $self->_number_nodes;
        $self->_find_readers;
        $self->_scan;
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
        return $all->may_be('container') ? $LIST : $all->kinds;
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
                push @home,  $name;
            }
            # (a closure that is only called hangs off the variables it captures, and nothing reads it)
            for my $made ( map { $_->consumers->@* } grep { $_->operation eq 'MakeCell' || $_->operation eq 'CellParam' } $graph->component ) {
                next if $made->operation ne 'AnonSub' || exists $number{ refaddr($made) } || grep { !exists $number{ refaddr($_) } } $made->inputs->@*;
                $number{ refaddr($made) } = scalar @nodes;
                push @nodes, $made;
                push @home,  $name;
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

    # --- PLACES: what holds values, and is reached by a name or a reference ---
    #
    # A PLACE is a variable, by its declaration, or an array, a hash or a sub, by where it is made; and an
    # element of one, by its key. It has three types, each an item of the loop after the nodes: what ANY write
    # gives it (whole), what OTHERS than its own name in the sub that declares it do, and what a sub that may
    # run at any time does (always). An array or a hash has the join of all its elements as its whole type.

    # _new_item() -> the number of one more item of the loop.
    method _new_item () {
        push @type,    $NONE;
        push @waiting, false;
        return $#type;
    }

    # _place($name) -> the number of the place of that name.
    method _place ($name) {
        return $place{$name} //= do {
            my $p = $self->_new_item;
            $self->_new_item for 1 .. 5;
            $p;
        };
    }

    # _element($c, $key) -> the place of an element of array or hash $c; no key: of one that is not known.
    method _element ( $c, $key ) {
        my $p = $self->_place( defined $key ? "in $c $key" : "in $c" );
        if ( !defined $in[$p] ) {
            $in[$p]   = $c;
            $some[$p] = 1 if !defined $key;
            $key[$p]  = $key;
            push $elements[$c]->@*, $p;
            $self->_wake($c);
        }
        return $p;
    }

    # _ask($item) -> its type, for the rule that is running: it is looked at again when that grows.
    method _ask ($item) {
        # (what is written anywhere concerns all: _give looks at every item again when that grows)
        return $type[$item] if $now < 0 || $item >= $unknown && $item <= $unknown + $TIED;
        my $to = $askers[$item] //= [];
        push $to->@*, $now if !$to->@* || $to->[-1] != $now;
        return $type[$item];
    }
    # _is_so($item) -> is it more than None? That it is stays so.
    method _is_so ($item) { return !$type[$item]->is_none || !$self->_ask($item)->is_none }
    method _ask_node ($node) { return $node isa Chalk::IR::Value ? $self->_ask( $self->_number($node) ) : $SCALAR }
    method _number ($node)   { return $number{ refaddr($node) } // die 'no node of this program: ' . $node->operation . "\n" }

    # _give($item, $type): it has that too.
    method _give ( $item, $more ) {
        my $is = $type[$item]->join($more);
        return if $is == $type[$item];
        $type[$item] = $is;
        if ( $item >= $unknown && $item <= $unknown + $TIED ) { $self->_wake_all( 0 .. $#nodes, grep { $job[$_] } @nodes .. $#job ) }
        else { $self->_wake($item) }
        return;
    }
    method _wake ($item) {
        $self->_wake_all( $readers[$item]->@* ) if $readers[$item];
        my $to = $askers[$item] // return;
        $askers[$item] = undef;    # (each asks again as it runs)
        $self->_wake_all($to->@*);
        return;
    }
    method _wake_all (@items) {
        for my $j (@items) {
            next if $waiting[$j];
            $waiting[$j] = true;
            push @todo, $j;
        }
        return;
    }

    # _has($place, $which) -> its whole type, or what others write there: with what is written to places
    # that are not known, and for an element with what is written by a key that is not.
    method _has ( $p, $which = 0 ) {
        my $is = $self->_ask( $p + $which )->join( $self->_ask($unknown) );
        my $c  = $in[$p] // return $is;
        return $is->join( $self->_ask($c) ) if $some[$p];
        return $is->join( $self->_ask( $self->_element( $c, undef ) ) );
    }
    # _any_time($place) -> what may be written there at any time, or a tie gives.
    method _any_time ($p) {
        return $SCALAR if $ties && grep { $self->_is_so( $_ + $TIED ) } $p, $unknown, $in[$p] // ();
        my $is = $self->_ask( $p + $ALWAYS )->join( $self->_ask( $unknown + $ALWAYS ) );
        my $c  = $in[$p] // return $is;
        return $is->join( $self->_ask( ( $some[$p] ? $c : $self->_element( $c, undef ) ) + $ALWAYS ) );
    }

    # _variable($node) -> the place of the variable it names, by its own name: a `my` belongs to a sub, and
    # a shared one, a package's and a field to the program.
    method _variable ($node) {
        my $op = $node->operation;
        my $i  = $self->_number($node);
        return $variable[$i] //= do {
            if    ( $op eq 'LexicalAccess' ) { $self->_place( $node->shared ? 'my ' . $node->global_key( $node->sigil ) : "my $home[$i] " . $node->name ) }
            elsif ( $op eq 'EntryDef' )      { $self->_place( 'our ' . $node->sigil . $node->qualified_name ) }
            elsif ( $op eq 'FieldAccess' || $op eq 'FieldInit' ) { $self->_place( 'field ' . $node->field_stash . ' ' . $node->field_index ) }
            elsif ( $op eq 'MakeCell' )      { $located{"$home[$i] " . $node->cell_name} // $self->_place( "my $home[$i] " . $node->cell_name ) }
            elsif ( $AGGREGATE{$op} && defined $node->symbol && $node->symbol !~ /::/ && $self->_is_aggregate($node) ) {
                my $name = ( $op eq 'HashLiteral' ? '%' : '@' ) . $node->symbol;
                $located{$name} // $self->_place("my $home[$i] $name");
            }
            else { $self->_place("made $i") }
        };
    }

    # _cells($cell) -> the places a closure's variable may be, or the one that a MakeCell shares.
    method _cells ($cell) {
        return $self->_places_of( $cell->inputs->[0] ) if $cell->operation eq 'MakeCell' && $cell->of_element;
        return $self->_variable($cell) if $cell->operation ne 'CellParam';
        my @at;
        for my $made ( ( $makers{ $home[ $self->_number($cell) ] } // [] )->@* ) {
            my $given = $made->inputs->[ $cell->index ] // next;
            push @at, $self->_cells($given);
        }
        return @at;
    }

    # _places_of($node) -> the places it names: none yet, or $unknown for any.
    method _places_of ($node) {
        my $op = $node->operation;
        return $self->_cells( $node->inputs->[0] ) if $op eq 'CellRead';
        return $self->_cells($node) if $op eq 'MakeCell' || $op eq 'CellParam';
        if ( $op eq 'Subscript' ) {
            my ( $base, $key ) = $node->inputs->@*;
            my $of = $self->_container($base);
            return $unknown if $of->leads_anywhere;
            my $name = $self->_key( $node, $key );
            return map { ( $self->_element( $_, $name ), $self->_ask( $_ + $STANDS )->places ) } $of->places;
        }
        # (a sub that is a variable gives the variable)
        return $unknown if $op eq 'Call';
        if ( $op eq 'PostfixDeref' ) {
            my $of = $self->_ask_node( $node->inputs->[0] );
            return $unknown if $of->leads_anywhere && !$of->is_none;
            return $of->places;
        }
        my $p = $self->_variable($node);
        return ( $p, $self->_ask( $p + $STANDS )->places );
    }

    # _container($node) -> the arrays and hashes that an operand is, or leads to.
    method _container ($node) { return $self->_ask_node($node)->as_container }

    # _key($element, $by) -> a constant key as perl makes a string of it, an index as a whole number, or undef:
    # an index from the end is another element after a push.
    method _key ( $element, $by ) {
        $by = $by->inputs->[0] while $by->operation eq 'Coerce';
        return undef if $by->operation ne 'Constant' || $uncertain && $uncertain == $by;
        my $name = $by->value // '';
        return $name if ( $element->kind // '' ) ne 'array';
        return $name =~ /\A([0-9]+)(?:\.[0-9]*)?\z/ ? 0 + $1 : undef;
    }

    # --- WRITES ---------------------------------------------------------------

    # _put($place, $type, $sub, $mine): a write in that sub; mine, by the own name of a `my` in the sub that declares it.
    method _put ( $p, $has, $sub, $mine = false ) {
        my $always = defined $sub && $self->_is_so( $self->_sub_item($sub) );
        my $c      = $in[$p];
        for my $of ( $p, $c // () ) {
            $self->_give( $of,           $has );
            $self->_give( $of + $OTHERS, $has ) if !$mine;
            $self->_give( $of + $ALWAYS, $has ) if $always;
            $self->_writes( $sub, $of ) if defined $sub;    # (what is made is no write to what was there)
        }
        return;
    }
    # _store($target, $type): a write to each place the target may be.
    method _store ( $target, $has ) {
        return if $has->is_none;
        my $sub  = $home[ $self->_number($target) ];
        my $mine = $target->operation eq 'MakeCell' || $target->operation eq 'LexicalAccess' && !$target->shared;
        $self->_put( $_, $has, $sub, $mine ) for $self->_places_of($target);
        return;
    }
    # _fill(\@containers, $type, $sub): elements of them get it, by a key that is not known.
    method _fill ( $containers, $has, $sub ) {
        $self->_put( $self->_element( $_, undef ), $has, $sub ) for $containers->@*;
        return;
    }
    # _containers($type) -> their numbers, or $unknown for any.
    method _containers ($of) { return $of->is_none ? () : $of->leads_anywhere ? $unknown : $of->places }


    # WHAT A SUB MAY WRITE, by itself or by a sub it runs: $writes{SUB}{PLACE}, a place + $MOVED where
    # the elements of an array or a hash move or go. A write is handed on to each sub that may run this one.
    method _writes ( $sub, $what ) {
        my @to = ($sub);
        while ( defined( my $s = shift @to ) ) {
            next if $writes{$s}{$what}++;
            push @to, keys( ( $runs_it{$s} // {} )->%* );
            my $waiting = delete $write_asked{"$s $what"} // next;
            $self->_wake_all( $waiting->@* );
        }
        return;
    }
    method _may_write ( $sub, $what ) {
        return true if $writes{$sub}{$what};
        push $write_asked{"$sub $what"}->@*, $now;
        return false;
    }
    # _runs($sub, $other): the one may run the other.
    method _runs ( $sub, $other ) {
        $self->_give( $self->_sub_item($other), $INT ) if $self->_is_so( $self->_sub_item($sub) );
        return if $runs_it{$other}{$sub}++;
        $self->_writes( $sub, $_ ) for keys( ( $writes{$other} // {} )->%* );
        return;
    }
    # _sub_item($sub) -> an item that is not None where the sub may run at any time.
    method _sub_item ($sub) { return $sub_item{$sub} //= $self->_new_item }

    # _subs($call) -> [ the subs of the program that a call may run, and $NOT_READ where it may run another ].
    method _subs ($call) {
        my $kind = $call->dispatch_kind // '';
        return $self->_code_of( $self->_input( $call, 0 ) ) if $kind eq 'indirect';
        my @of;
        if ( $kind eq 'builtin' ) {
            push @of, $call->sort_cmp_body if defined $call->sort_cmp_body;
            push @of, $NOT_READ            if $call->runs_a_file;
        }
        elsif ( $kind eq 'direct' ) {
            my $given = $place{ 'our &' . $call->name };
            @of = $self->_code_of( $self->_ask($given) )->@* if defined $given;
            push @of, $call->name if $graphs->{ $call->name };
            push @of, $NOT_READ   if !@of && !defined $given && !$call->xs;
        }
        elsif ( $kind eq 'method' ) {
            my $name  = $call->name =~ s/.*:://sr;
            my @given = ( $assigned{$name} // [] )->@*;
            for my $p (@given) { push @of, $self->_code_of( $self->_ask($p) )->@* }
            push @of, ( $methods{$name} // [] )->@*;
            push @of, ( $methods{AUTOLOAD} // [] )->@*;
            push @of, $NOT_READ if !$whole || !@of && !@given;
        }
        else { push @of, $NOT_READ }
        return \@of;
    }
    # _code_of($type) -> [ the subs that a reference to code may lead to ].
    method _code_of ($code) {
        return [$NOT_READ] if $code->leads_anywhere;
        my @of = map { $code_at{$_} // $NOT_READ } $code->places;
        return \@of;
    }

    # --- WHAT A READ HAS: from its memory back to the last write by the same path --------
    #
    # A PATH is how the program names a place, each part of it one version: `$x`, `$$r`, `$h->{n}`. Two
    # that are the same name the same place at every point. The parts are written as their SOURCES: a
    # constant, a place that a read had no write to, or the node that made the value.

    # _source($node) -> the source of its value, or undef while that is not known.
    method _source ($node) {
        my $op = $node->operation;
        return 'k' . ( $node->value // '' ) if $op eq 'Constant' && !( $uncertain && $uncertain == $node );
        return $self->_source( $node->inputs->[0] ) if $op eq 'Coerce' && !$overloads;
        if ( $op eq 'Phi' ) {
            my %in = map { ( refaddr($_) => $_ ) } grep { blessed($_) && $_ != $node } $node->inputs->@*;
            return $self->_source( values %in ) if keys %in == 1;
        }
        my $i = $self->_number($node);
        return "n$i" unless $HAS_SOURCE{$op};
        $self->_ask($i);
        return $source[$i];
    }
    # _base($node) -> the source of the array or hash that it is, or leads to.
    method _base ($node) {
        my $op = $node->operation;
        return 'v' . $self->_variable($node) if $op eq 'EntryDef' || $op eq 'FieldAccess' || $op eq 'LexicalAccess' && $node->sigil ne '$';
        return $self->_base( $node->inputs->[0] ) if $op eq 'PostfixDeref' && $node->sigil ne '$' || $op eq 'Ref' && $node->inputs->[0] isa Chalk::IR::Value && $self->_is_aggregate( $node->inputs->[0] );
        return $self->_source($node);
    }
    method _is_aggregate ($node) { my $t = $node->stamp; return $t && ( $t->is('Array') || $t->is('Hash') || $t->is('List') ) ? true : false }

    # _path($node) -> { id, at: the item that has its places, key: a constant one }, or undef while a part is not known.
    method _path ($node) {
        my $op = $node->operation;
        my ( $id, $key, @parts );
        if ( $op eq 'Subscript' ) {
            my ( $base, $by ) = $node->inputs->@*;
            @parts = ( $self->_base($base), $self->_source($by) );
            return undef if !defined $parts[0] || !defined $parts[1];
            $id  = "$parts[0]\[$parts[1]";
            $key = $self->_key( $node, $by );
        }
        elsif ( $op eq 'PostfixDeref' ) {
            @parts = ( $self->_source( $node->inputs->[0] ) );
            return undef if !defined $parts[0];
            $id = "\$$parts[0]";
        }
        else {
            my @at = $self->_places_of($node);
            return undef unless @at;
            $id = @at == 1 ? "v$at[0]" : 'V' . $self->_variable($node);
        }
        my $path = $path{$id} //= { id => scalar keys %path, at => $self->_new_item, key => $key, base => $parts[0], parts => \@parts, 
            counted => $op eq 'Subscript' && $counted{ join ' ', map { $self->_number($_) } $node->inputs->@* },
        };
        # (an index that may be from the end is another element once the array has another length)
        $path->{from_end} = !defined $key && !$path->{counted} if $op eq 'Subscript' && ( $node->kind // '' ) eq 'array';
        $self->_give( $path->{at}, $_ == $unknown ? $SCALAR->as_container : Chalk::IR::Analysis::Flow::Type->container($_) ) for $self->_places_of($node);
        return $path;
    }

    # _read($node) -> what a read has; and its source is known then.
    method _read ($node) {
        my $path = $self->_path($node) // return $NONE;
        my ( $is, $from ) = $self->_version( $path, $node->mem_in, $home[ $self->_number($node) ] )->@*;
        my $at = $self->_ask( $path->{at} );
        my @at = $at->places;
        @at = ($unknown) if $at->leads_anywhere;
        for my $p (@at) {
            my $more = $self->_any_time($p);
            next if $more->is_none;
            $is   = $is->join($more);
            $from = undef;
        }
        $from = undef if grep { $own[ $in[$_] // $_ ] } @at;
        $found = $from // 'n' . $self->_number($node) unless $is->is_none;
        return $is;
    }

    # _version($path, $memory, $sub) -> [ what the path has there, its source ]
    method _version ( $path, $m, $sub ) {
        my $is = $NONE;
        my $from;
        while ( blessed($m) && $m->operation ne 'MemStart' ) {
            if ( $m->operation eq 'Phi' ) {
                my $i = $self->_number($m);
                if ( !$self->_is_so( $changed{"$path->{id} $i"} //= $self->_job( '_change', $path, $m ) ) ) {
                    $m = $self->_above($m);
                    next;
                }
                my $has = $self->_ask( $version{"$path->{id} $i"} //= $self->_job( '_meet', $path, $m ) );
                return [ $is->join($has), $from // "p$i $path->{id}" ];
            }
            my ( $what, $has, $value ) = $self->_effect( $path, $m )->@*;
            if ($what) {
                $is = $is->join($has);
                return [ $is, $from // ( $value ? $self->_source($value) : undef ) // 'm' . $self->_number($m) . " $path->{id}" ] if $what == $SAME;
                $from //= 'm' . $self->_number($m) . " $path->{id}";
                return [ $is->join( $self->_whole( $path, true ) ), $from ] if $what == $GONE;
            }
            $m = $m->mem_in;
        }
        return [ $is->join( $self->_whole($path) ), $from // "s$sub $path->{id}" ];
    }

    # _whole($path, $moved) -> what any write gives the places it may be. An element may be absent, but for
    # one that a loop over all of them is at, while none moves.
    method _whole ( $path, $moved = false ) {
        my $at = $self->_ask( $path->{at} );
        return $SCALAR if $at->leads_anywhere;
        my $is = $NONE;
        for my $p ( $at->places ) {
            $is = $is->join( $self->_has($p) );
            $is = $is->join($UNDEF) if defined $path->{base} && defined $in[$p] && ( $moved || !$path->{counted} );
        }
        return $is;
    }

    # _change($path, $phi) -> not None if an operation may write the path on a way to where ways meet, from the
    # memory above it, that all of them come from. If none does, the path has there what it has above.
    # At the top of a loop a part that the loop makes anew was another one on the turn before.
    method _change ( $path, $phi ) {
        my $region = $phi->region;
        return $INT if $region->operation eq 'Loop' && grep { $self->_varies( $_, $region ) } $path->{parts}->@*;
        for my $m ( $self->_between($phi)->@* ) {
            if ( $m->operation eq 'Phi' ) {
                return $INT if $self->_is_so( $changed{ "$path->{id} " . $self->_number($m) } //= $self->_job( '_change', $path, $m ) );
                next;
            }
            my $i = $self->_number($m);
            $self->_ask($i) if !$reached[$i];
            return $INT if $reached[$i] && $self->_effect( $path, $m )->[0];
        }
        return $NONE;
    }
    # _between($phi) -> the memory operations on the ways to it from above; of an inner meeting, that one for them all.
    method _between ($phi) {
        return $between{ $self->_number($phi) } //= do {
            my %seen = map { ( $self->_number($_) => true ) } $phi, $self->_above($phi) // ();
            my ( @all, @look );
            push @look, $phi->inputs->@*;
            while (@look) {
                my $m = pop @look;
                next if !blessed($m) || $m->operation eq 'MemStart' || $seen{ $self->_number($m) }++;
                push @all,  $m;
                push @look, $m->operation eq 'Phi' ? $self->_above($m) : $m->mem_in;
            }
            \@all;
        };
    }
    # _above($m) -> the memory that every way to $m comes by last; undef for the start.
    method _above ($m) {
        my @look = ($m);
        while (@look) {
            my $at = $look[-1];
            my $i  = $self->_number($at);
            if ( defined $depth[$i] ) { pop @look; next }
            my @from;
            if ( $at->operation eq 'Phi' ) {
                @from = $at->inputs->@*;
                $#from = 0 if $at->region->operation eq 'Loop';
            }
            elsif ( $at->operation ne 'MemStart' ) { @from = ( $at->mem_in ) }
            my @first = grep { blessed($_) && !defined $depth[ $self->_number($_) ] } @from;
            if (@first) {
                # shortcut: only a goto into a loop makes such a ring; B::SoN refuses them.
                die "Flow: a memory that comes before itself\n" if @look > @nodes;
                push @look, @first;
                next;
            }
            my ( $above, @other ) = @from;
            for my $m (@other) {
                my $other = $m;
                while ( blessed($above) && blessed($other) && $above != $other ) {
                    my ( $x, $y ) = ( $self->_number($above), $self->_number($other) );
                    if ( $depth[$x] >= $depth[$y] ) { $above = $above[$x] }
                    else                            { $other = $above[$y] }
                }
                $above = undef if !blessed($other);
            }
            $above[$i] = $above;
            $depth[$i] = blessed($above) ? 1 + $depth[ $self->_number($above) ] : 0;
        }
        return $above[ $self->_number($m) ];
    }

    # _meet($path, $phi) -> what a path has where ways meet that change it.
    method _meet ( $path, $phi ) {
        my $region = $phi->region;
        my $sub    = $home[ $self->_number($phi) ];
        my $is     = $NONE;
        if ( $region->operation eq 'Loop' && grep { $self->_varies( $_, $region ) } $path->{parts}->@* ) {
            $is = $self->_whole($path);
            return $is;
        }
        my @ways = $region->inputs->@*;
        for my $k ( 0 .. $phi->inputs->$#* ) {
            my $way = $ways[$k];
            $self->_ask( $self->_number($way) ) if blessed($way);
            $is = $is->join( $self->_version( $path, $phi->inputs->[$k], $sub )->[0] ) if !blessed($way) || $self->_goes_on($way);
        }
        return $is;
    }

    # _effect($path, $m) -> [ $SAME, type, value ]: it writes this path; [ $MAY, type ]: it may write one of its
    # places; [ $GONE, type ]: another element may be there now; [0]: neither.
    method _effect ( $path, $m ) {
        my $op = $m->operation;
        my $is = $NONE;
        my $may = 0;
        for my $w ( $self->_written($m) ) {
            my ( $target, $has, $value ) = $w->@*;
            my $by = $self->_path($target) // next;
            return [ $SAME, $has, $value ] if $by == $path && !$w->[3];
            return [ $GONE, $is ] if $path->{from_end} && defined $by->{base} && $self->_is_in( $path, $self->_container( $target->inputs->[0] ) );
            next unless $self->_may_be_one( $path, $by );
            $is  = $is->join($has);
            $may = $MAY;
        }
        my ( $moved, $grows ) = $self->_moved($m);
        return [ $GONE, $is ] if $moved && ( !$grows || $path->{from_end} ) && $self->_is_in( $path, $moved );
        if ( $op eq 'Call' && ( $m->is_sub_call || $self->_subs($m)->@* ) ) {
            my @at = $self->_ask( $path->{at} )->places;
            # (what only the sub that declares it writes, by its name, no call writes)
            return [ $may, $is ] if @at && !grep { defined $in[$_] || !$self->_has( $_, $OTHERS )->is_none } @at;
            # (a call by a name may run the same subs wherever it is)
            my $kind = $m->dispatch_kind;
            my $of   = $kind eq 'direct' || $kind eq 'method' ? "$kind " . $m->name : $self->_number($m);
            my $does = $self->_ask( $called{"$path->{id} $of"} //= $self->_job( '_called', $path, $m ) );
            return [ $GONE, $is ] if $does == $STR;
            if ( !$does->is_none ) {
                $is  = $is->join( $self->_has( $_, defined $in[$_] ? 0 : $OTHERS ) ) for @at;
                $may = $MAY;
            }
        }
        return [ $may, $is ];
    }

    # _called($path, $call) -> Int if a sub it runs may write the path, Str if one may write anything or move elements.
    method _called ( $path, $call ) {
        my $at = $self->_ask( $path->{at} );
        return $NONE if $at->is_none;
        return $STR  if $at->leads_anywhere;
        my $does = $NONE;
        my @run  = $self->_subs($call)->@*;
        my @at   = $at->places;
        for my $sub (@run) {
            return $STR if $self->_may_write( $sub, $unknown );
            for my $p (@at) {
                my $c    = $in[$p];
                my $what = $some[$p] ? $c : $p;
                return $STR if defined $c && $self->_may_write( $sub, $c + $MOVED );
                $does = $INT if $self->_may_write( $sub, $what ) || defined $c && $self->_may_write( $sub, $self->_element( $c, undef ) );
            }
        }
        return $does;
    }

    # _may_be_one($path, $other) -> may two paths, that are not one, name one place?
    method _may_be_one ( $x, $y ) {
        # (two elements of a list of arguments may be one variable: such a list is no container of ours)
        return false if defined $x->{key} && defined $y->{key} && $x->{base} eq $y->{base} && $x->{key} ne $y->{key} && !$self->_ask( $x->{at} )->leads_anywhere;
        my ( $at, $by ) = map { $self->_ask( $_->{at} ) } $x, $y;
        return false if $at->is_none || $by->is_none;
        return true if $at->leads_anywhere || $by->leads_anywhere;
        my %there = map { ( $_ => 1 ) } $by->places;
        for my $p ( $at->places ) {
            return true if $there{$p};
            my $c = $in[$p] // next;
            if ( $some[$p] ) { return true if grep { defined $in[$_] && $in[$_] == $c } $by->places }
            else { return true if $there{ $self->_element( $c, undef ) } }
        }
        return false;
    }
    # _is_in($path, $containers) -> may the path be an element of one of them?
    method _is_in ( $path, $containers ) {
        my $at = $self->_ask( $path->{at} );
        return false if $at->is_none || $containers->is_none;
        return true if $at->leads_anywhere || $containers->leads_anywhere;
        my %there = map { ( $_ => 1 ) } $containers->places;
        return grep { defined $in[$_] && $there{ $in[$_] } } $at->places;
    }

    # _written($m) -> [ target, type, value, is it only maybe written ] for each scalar that a node writes.
    method _written ($m) {
        my $op = $m->operation;
        if ( $op eq 'Assign' ) {
            my @in = $m->inputs->@*;
            if ( !defined $m->targets ) {
                return () if $self->_is_whole_target( $in[0] ) || !$self->_is_place( $in[0] ) && $in[0]->operation ne 'Call';
                return [ $in[0], $self->_ask_node( $in[1] ), $in[1] ];
            }
            my @value = splice @in, $m->targets;
            my @each;
            for my $k ( 0 .. $#in ) {
                last if $self->_is_whole_target( $in[$k] );
                push @each, [ $in[$k], $self->_nth( \@value, $k )->@* ] if $self->_is_place( $in[$k] );
            }
            return @each;
        }
        if ( $op eq 'EntryWrite' || $op eq 'CellWrite' ) {
            my ( $target, $value ) = $m->inputs->@*;
            return () if $op eq 'EntryWrite' && $target->sigil !~ /\A[\$&]\z/;
            # (a name that is made to stand for another variable: put back, it has what it had)
            if ( $op eq 'EntryWrite' && $m->binds && $target->sigil eq '$' ) {
                my $of = $value->operation eq 'Ref' ? $value->inputs->[0] : undef;
                return $of && $self->_is_place($of) ? [ $target, $self->_ask_node($of), $of ] : [ $target, $SCALAR ];
            }
            return [ $target, $self->_ask_node($value), $value ];
        }
        if ( $op eq 'FieldInit' ) { return [ $m, $self->_ask_node( $m->inputs->[1] ), $m->inputs->[1] ] }
        if ( $op eq 'MakeCell' ) {
            return () if $m->of_element || $located{ $home[ $self->_number($m) ] . ' ' . $m->cell_name };
            return [ $m, $self->_ask_node( $m->inputs->[0] ), $m->inputs->[0] ];
        }
        if ( ( $op eq 'RegexSubst' || $op eq 'Transliterate' ) && $m->is_in_place || $op eq 'Call' && $m->writes_first_argument ) {
            my $target = $m->inputs->[0];
            return $self->_is_place($target) ? [ $target, $STR, undef, true ] : ();
        }
        return ();
    }
    method _is_place ($node) {
        my $op = $node->operation;
        return $op eq 'PostfixDeref' || $op eq 'LexicalAccess' || $op eq 'EntryDef' ? $node->sigil eq '$' : $PLACE{$op} // false;
    }
    method _is_whole_target ($node) {
        my $op = $node->operation;
        return ( $op eq 'PostfixDeref' || $op eq 'LexicalAccess' || $op eq 'EntryDef' ) && ( $node->sigil eq '@' || $node->sigil eq '%' );
    }

    # _nth(\@list, $k) -> [ what the value at a position of a list is, its node ], or any of those that may be there.
    method _nth ( $list, $k ) {
        for my $at ( 0 .. $list->$#* ) {
            my $node = $list->[$at];
            my $is   = $self->_ask_node($node);
            if ( $is->may_be('several') || $is->may_be('container') ) {
                my $all = $UNDEF;
                $all = $all->join( $self->_each($_) ) for $list->@[ $at .. $list->$#* ];
                return [$all];
            }
            return [ $is, $node ] if $at == $k;
        }
        return [$UNDEF];
    }

    # _each($node) -> what each value is that an operand of a list gives.
    method _each ($node) {
        if ( $node->operation eq 'Call' && $node->lists_a_hash ) { return $self->_lends($node) ? $self->_contents( $self->_container( $node->inputs->[0] ) ) : $STR }
        my $is = $self->_ask_node($node);
        return $self->_contents($is) if $is->may_be('container');
        return $is->may_be('several') ? $SCALAR : $is;
    }
    # _lends($node) -> does the call give the elements of its array or hash themselves, not copies?
    method _lends ($node) {
        return false if $node->operation ne 'Call' || !$node->is_builtin;
        my $as = Chalk::Grammar::Perl::CoreTable::declared( $node->name ) // return false;
        # (`values` in scalar context, a number, is declared apart)
        for my $one ( $as->@* ) { return true if ( $one->{attributes}{elements} // '' ) eq 'container' }
        return false;
    }
    # _contents($containers) -> what an element of them is, that is there.
    method _contents ($of) {
        return $SCALAR if $of->leads_anywhere;
        my $is = $of->is_none ? $NONE : $self->_ask($unknown);
        for my $c ( $of->places ) {
            $is = $is->join( $self->_ask($c) );
            $is = $is->join( $self->_has($_) ) for $self->_ask( $c + $STANDS )->places;
        }
        return $is;
    }

    # _moved($m) -> the arrays and hashes whose elements move or go there, or that only grow
    method _moved ($m) {
        my $op = $m->operation;
        if ( $op eq 'Assign' ) {
            for my $target ( $m->inputs->@[ 0 .. ( $m->targets // 1 ) - 1 ] ) { return $self->_container($target) if $self->_is_whole_target($target) }
            return ();
        }
        return $self->_container( $m->inputs->[0] ) if $op eq 'EntryWrite' && $m->inputs->[0]->sigil =~ /\A[\@%]\z/ || $op eq 'Delete' || $op eq 'ElemRestore';
        return () if $op ne 'Call' || !$m->is_builtin;
        my $does = Chalk::Grammar::Perl::TypeLibrary::moves( $m->name ) // return ();
        return ( $self->_container( $m->inputs->[0] ), $does->{grows} );
    }
    # _added($call, $does) -> the operands that it puts into its array.
    method _added ( $call, $does ) { return defined $does->{adds} ? $call->inputs->@[ $does->{adds} .. $call->inputs->$#* ] : () }

    # _write($node): what it writes, joined into the places it may write.
    method _write ($node) {
        my $sub = $home[ $self->_number($node) ];
        my $op  = $node->operation;
        my @in  = $node->inputs->@*;
        for my $w ( $self->_written($node) ) {
            my $target = $w->[0];
            $self->_store( $target, $w->[1] );
            # (an array may have holes before an element that is written)
            next if !$self->_is_of_array($target) || ( $self->_key( $target, $target->inputs->[1] ) // 1 ) eq '0';
            my $path = $self->_path($target);
            if ( !defined $path || !$path->{counted} ) { $self->_holes( $self->_container( $target->inputs->[0] ), $sub ) }
        }
        my ($moved) = $self->_moved($node);
        if ($moved) { $self->_writes( $sub, $_ + $MOVED ) for $self->_containers($moved) }
        if ( $op eq 'Delete' && $self->_is_of_array($node) ) { $self->_holes( $moved, $sub ) }

        if ( $op eq 'Call' && $node->is_builtin ) {
            $self->_run( $node, $sub );
            $self->_write_builtin( $node, $sub );
        }
        elsif ( $op eq 'Call' ) { $self->_run( $node, $sub ) }
        elsif ( $op eq 'LocalAlias' ) { $self->_give( $self->_place( 'our $main::' . $node->name ), $SCALAR ) }
        elsif ( $op eq 'Assign' && defined $node->targets ) {
            my @value = splice @in, $node->targets;
            for my $target (@in) {
                next if !$self->_is_whole_target($target);
                my @to = $self->_containers( $self->_container($target) );
                for my $from (@value) { $self->_fill( \@to, $self->_each($from), $sub ) }
            }
        }
        elsif ( $op eq 'Assign' || $op eq 'EntryWrite' ) {
            my ( $target, $value ) = @in;
            my $whole = $self->_is_whole_target($target);
            my $binds = $op eq 'EntryWrite' && $node->binds;
            if ( $whole && !$binds ) {
                my @to = $self->_containers( $self->_container($target) );
                $self->_copy( $self->_container($value), \@to, $value, $sub );
            }
            elsif ($whole) { $self->_give( $self->_variable($target) + $STANDS, $self->_container($value) ) }
            elsif ( $binds && $target->sigil eq '$' ) {
                my $p = $self->_variable($target);
                for my $q ( $self->_containers( $self->_ask_node($value) ) ) { $self->_give( $p + $STANDS, Chalk::IR::Analysis::Flow::Type->container($q) ) if $q != $p }
            }
        }
        return;
    }
    # _write_builtin($call, $sub): what a builtin puts into the variables of a comparator and into an array; and
    # what tie and bless say of a place.
    method _write_builtin ( $node, $sub ) {
        my $what = $node->inputs->[0];
        if ( defined $node->sort_cmp_body ) {
            my $all = $NONE;
            for my $in ( $node->inputs->@* ) { $all = $all->join( $self->_each($in) ) }
            my $package = $node->sort_package;
            $self->_put( $self->_place("our \$${package}::a"), $all, $sub );
            $self->_put( $self->_place("our \$${package}::b"), $all, $sub );
        }
        my $does = Chalk::Grammar::Perl::TypeLibrary::moves( $node->name );
        if ($does) {
            my $of = $self->_container($what);
            my @to = $self->_containers($of);
            for my $in ( $self->_added( $node, $does ) ) { $self->_fill( \@to, $self->_each($in), $sub ) }
            $self->_holes( $of, $sub ) if $does->{holes};
        }
        if ( $node->is_tie_builtin ) {
            my @tied = $self->_is_place($what) ? $self->_places_of($what) : $self->_containers( $self->_container($what) );
            $self->_give( $_ + $TIED, $INT ) for @tied;
        }
        if ( $node->blesses ) { $self->_give( $_ + $BLESSED, $INT ) for $self->_containers( $self->_input( $node, 0 ) ) }
        return;
    }
    # _is_of_array($node) -> is it an element of an array?
    method _is_of_array ($node) { return $node isa Chalk::IR::Node::Subscript && ( $node->kind // '' ) eq 'array' || $node->operation eq 'Delete' && ( $node->kind // '' ) eq 'array' }
    # _holes($arrays, $sub): an element of them may be there and undef.
    method _holes ( $of, $sub ) {
        my @of = $self->_containers($of);
        $self->_fill( \@of, $UNDEF, $sub );
        return;
    }
    # _run($call, $sub): the subs that it may run, there. One that is not read may write what it can reach.
    # shortcut: that is any place; stage 6 finds what it is given.
    method _run ( $call, $sub ) {
        for my $s ( $self->_subs($call)->@* ) {
            $self->_runs( $sub, $s );
            $self->_give( $unknown + $ALWAYS, $SCALAR ) if $s eq $NOT_READ;
        }
        return;
    }
    # _copy($from, \@to, $value, $sub): the elements of an array or hash, by their keys, into others.
    method _copy ( $from, $to, $value, $sub ) {
        for my $t ( $to->@* ) {
            if ( $from->leads_anywhere || grep { ( $is_hash[$_] // false ) != ( $is_hash[$t] // false ) } $from->places ) {
                $self->_fill( [$t], $self->_each($value), $sub );
                next;
            }
            for my $c ( $from->places ) {
                $self->_ask($c);    # (it grows with each new element)
                my @all = ( $elements[$c] // [] )->@*;
                for my $e (@all) { $self->_put( $self->_element( $t, $key[$e] ), $self->_ask($e), $sub ) }
            }
        }
        return;
    }

    # --- NAMES, REFERENCES AND WHAT THEY LEAD TO -----------------------------------

    method _name ($node) {
        my $op    = $node->operation;
        my $sigil = $op eq 'FieldAccess' ? '$' : $node->sigil;
        return Chalk::IR::Analysis::Flow::Type->container( $self->_variable($node) )->join( $self->_ask( $self->_variable($node) + $STANDS ) ) if $sigil eq '@' || $sigil eq '%';
        return $self->_widest($node) if $sigil ne '$';
        return $self->_read($node)   if $node->mem_in;
        # (one that no store of the graph names, as `$self`, was given its value elsewhere)
        return $SCALAR unless $stored{ $self->_variable($node) };
        my $is = $NONE;
        for my $p ( $self->_places_of($node) ) { $is = $is->join( $self->_has($p) )->join( $self->_any_time($p) ) }
        return $is;
    }
    method _element_read ($node) { return $self->_read($node) }
    method _dereferenced ($node) {
        my $sigil = $node->sigil;
        return $self->_read($node) if $sigil eq '$';
        return $self->_widest($node) if $sigil ne '@' && $sigil ne '%';
        my $of = $self->_ask_node( $node->inputs->[0] );
        return $overloads && $of->may_be('Blessed[Ref]') ? $SCALAR->as_container : $of->as_container;
    }

    # _to($place) -> a reference to it, of an object where one was blessed.
    method _to ( $p, $kind ) {
        my $is = Chalk::IR::Analysis::Flow::Type->ref_to( $kind, $p );
        return $self->_ask( $p + $BLESSED )->is_none && $self->_ask( $unknown + $BLESSED )->is_none ? $is : $is->join( $is->as_object );
    }
    method _reference ($node) {
        my $of = $node->inputs->[0];
        return $LIST   if $node->each;
        return $SCALAR if !blessed($of) || !( $of isa Chalk::IR::Value );
        my $op = $of->operation;
        if ( $self->_is_place($of) ) {
            return $self->_ask_node($of)->is_none ? $NONE : $SCALAR if defined $node->lvalue;
            my $is = $NONE;
            $is = $is->join( $_ == $unknown ? Chalk::IR::Analysis::Flow::Type->named('ScalarRef') : $self->_to( $_, 'ScalarRef' ) ) for $self->_places_of($of);
            return $is;
        }
        # (a sub by its name)
        return $self->_code( $of->value ) if $op eq 'Constant' && $of->stamp && $of->stamp->is('Code');
        my $has = $self->_ask_node($of);
        return $NONE if $has->is_none;
        if ( $has->may_be('container') ) {
            return Chalk::IR::Analysis::Flow::Type->named(qw(ArrayRef HashRef)) if $has->leads_anywhere;
            my $is = $NONE;
            $is = $is->join( $self->_to( $_, $is_hash[$_] ? 'HashRef' : 'ArrayRef' ) ) for $has->places;
            return $is;
        }
        return $SCALAR if $op eq 'EntryDef' || $has->may_be('several') || defined $node->lvalue;
        my $p = $self->_variable($node);
        $self->_give( $p, $has );
        return $self->_to( $p, 'ScalarRef' );
    }

    # What an array or a hash is made of: a reference to it, or itself where it is a `my`'s or a list.
    method _made ($node) {
        my $c     = $self->_variable($node);
        my $hash  = $node->operation eq 'HashLiteral';
        my $itself = $self->_is_aggregate($node);
        $is_hash[$c] = $hash;
        # (the values of a list are the variables themselves, for a loop over it to write)
        my $lends = $itself && !defined $node->symbol;
        my $even  = $hash;
        my $key;
        for my $in ( $node->inputs->@* ) {
            my $is = $self->_ask_node($in);
            if ($lends) {
                my @of = $self->_is_place($in) && $in->can('place') && $in->place ? $self->_places_of($in)
                    : map { $_ == $unknown ? $_ : $self->_element( $_, undef ) }
                    $is->may_be('container') ? $self->_containers($is)
                    : $self->_lends($in) ? $self->_containers( $self->_container( $in->inputs->[0] ) )
                    :                                                                       ();
                $self->_give( $c + $STANDS, Chalk::IR::Analysis::Flow::Type->container($_) ) for @of;
                next if @of;
            }
            if ( $is->may_be( 'several', 'container' ) ) {
                # (a hash in a list gives its keys and values in pairs: the values are elements of the new one)
                $even = false unless $is->may_be('container') && !$is->leads_anywhere && !grep { !$is_hash[$_] } $is->places;
                if   ( $even && !defined $key ) { $self->_copy( $is, [$c], $in, undef ) }
                else                            { $self->_put( $self->_element( $c, undef ), $self->_each($in), undef ) }
                $key = undef;
                next;
            }
            if ( $even && !defined $key ) {
                $key = $in->operation eq 'Constant' && !( $uncertain && $uncertain == $in ) ? 'k' . $in->value : 'n';
                next;
            }
            $self->_put( $self->_element( $c, $even && $key =~ /\Ak(.*)\z/s ? $1 : undef ), $is, undef );
            $key = undef;
        }
        return $itself ? Chalk::IR::Analysis::Flow::Type->container($c) : $self->_to( $c, $hash ? 'HashRef' : 'ArrayRef' );
    }
    method _collected ($node) {
        my ( $list, @more ) = $node->inputs->@*;
        my $of = $self->_container($list);
        $self->_put( $self->_element( $_, undef ), $self->_each($more[0]), undef ) for grep { $_ != $unknown } $self->_containers($of);
        return $of;
    }
    method _sub_made ($node) { return $self->_code( $node->name ) }
    method _code ($name) {
        my $p = $self->_place("code $name");
        $code_at{$p} = $graphs->{$name} ? $name : $NOT_READ;
        return $self->_to( $p, 'CodeRef' );
    }

    # What an assignment gives: the value of the one it wrote.
    method _assigned ($node) {
        return $self->_widest($node) if defined $node->targets || $self->_is_whole_target( $node->inputs->[0] );
        $found = $self->_source( $node->inputs->[1] );
        return $self->_input( $node, 1 );
    }

    # _varies($source, $loop) -> may the turn before have had another one there? A part that is made in the loop.
    method _varies ( $source, $loop ) {
        my ( $kind, $i ) = $source =~ /\A([nmp])([0-9]+)/ or return false;
        return $self->_made_in( $nodes[$i], $loop );
    }
    method _made_in ( $node, $loop ) {
        my $l = $self->_number($loop);
        return $made_in{ $self->_number($node) . " $l" } //= do {
            my $body = $body{$l} //= $self->_body($loop);
            my $is   = false;
            my %seen;
            my @look = ($node);
            while ( !$is && @look ) {
                my $at = pop @look;
                next if $seen{ $self->_number($at) }++;
                my $phi = $at->operation eq 'Phi';
                # (what a read reads, and where it stands: of a memory operation its own control)
                $is = grep { blessed($_) && $body->{ $self->_number( $_->operation eq 'Phi' ? $_->region : $_->control_in // $_ ) } } $at, $phi ? () : $at->mem_in;
                push @look, grep { blessed($_) } $at->inputs->@* if !$phi;
            }
            $is ? true : false;
        };
    }
    # _body($loop) -> the control nodes of a loop, from the ways back to its top.
    method _body ($loop) {
        my %in = ( $self->_number($loop) => true );
        my ( undef, @todo ) = $loop->inputs->@*;
        while (@todo) {
            my $at = pop @todo;
            next if !blessed($at) || $in{ $self->_number($at) }++;
            my $op = $at->operation;
            push @todo, $op eq 'Region' || $op eq 'Loop' ? $at->inputs->@* : $op eq 'Proj' || $op eq 'If' || $op eq 'Exc' ? $at->inputs->[0] : $at->control_in;
        }
        return \%in;
    }

    # _scan: what the program's text says of its places.
    method _scan () {
        # (a control node has no type, and may be the last: the places come after it all the same)
        $#type = $#waiting = $#nodes;
        $unknown = $self->_place('any');
        $writes{$NOT_READ}{$unknown} = 1;
        for my $name ( sort keys $graphs->%* ) { push $methods{ $name =~ s/.*:://sr }->@*, $name }
        for my $i ( 0 .. $#nodes ) {
            my $node = $nodes[$i];
            my $op   = $node->operation;
            if ( $op eq 'LexicalAccess' ) {
                my $p = $self->_variable($node);
                $located{ $node->sigil eq '$' ? "$home[$i] " . $node->name : $node->name } = $p if $node->sigil ne '$' ? $node->shared : $node->is_location;
                $is_hash[$p] = true if $node->sigil eq '%';
            }
            elsif ( $op eq 'EntryDef' ) {
                my $p = $self->_variable($node);
                $is_hash[$p] = true if $node->sigil eq '%';
                push $assigned{ $node->symbol =~ s/.*:://sr }->@*, $p if $node->sigil eq '&' && !defined $own[$p];
                # (a name that is no word is perl's; `$_`, `$a` and `$b` are a program's)
                $own[$p] = $node->is_perls_own || $node->symbol =~ /\A[^A-Za-z_]/;
                my $filled = Chalk::Grammar::Perl::TypeLibrary::filled( $node->name ) // ( $own[$p] ? ['Scalar'] : undef );
                my $has    = $filled ? Chalk::IR::Analysis::Flow::Type->named( $filled->@* ) : $node->sigil eq '$' ? $UNDEF : next;
                $self->_put( $node->sigil eq '$' ? $p : $self->_element( $p, undef ), $has, undef );
            }
            elsif ( $op eq 'AnonSub' ) { push $makers{ $node->name }->@*, $node }
            elsif ( $op eq 'NumGt' && $node->inputs->[0]->operation eq 'Count' && $node->inputs->[1]->operation eq 'Phi' ) {
                $counted{ $self->_number( $node->inputs->[0]->inputs->[0] ) . ' ' . $self->_number( $node->inputs->[1] ) } = true;
            }
        }
        for my $node (@nodes) {
            my $op = $node->operation;
            next unless $op eq 'Assign' || $op eq 'EntryWrite' || $op eq 'CellWrite';
            for my $target ( $node->inputs->@[ 0 .. ( $op eq 'Assign' && $node->targets || 1 ) - 1 ] ) {
                $stored{ $self->_variable($target) } = true if $target->operation eq 'LexicalAccess' || $target->operation eq 'EntryDef' || $target->operation eq 'FieldAccess';
            }
        }
        # (the text of a string eval may do anything)
        $self->_give( $unknown + $ALWAYS, $SCALAR ) if grep { $_->operation eq 'Coerce' && $_->stamp && $_->stamp->is('Code') } @nodes;
        for my $node ( grep { $_->operation eq 'FieldInit' || $_->operation eq 'EntryDef' } @nodes ) { $stored{ $self->_variable($node) } = true }
        # shortcut: what an overloaded operator or a tie runs may run at any time; stage 6 finds where.
        # (a name all in capitals is one that perl calls, as those of a tie are)
        my @any = ( 'DESTROY', $blesses ? 'AUTOLOAD' : (), $ties ? grep { /\A[A-Z][A-Z0-9_]+\z/ } sort keys %methods : () );
        my %handles = map { ( $_ => true ) } grep { defined $place{'our %main::SIG'} && ( $graphs->{$_} || $graphs->{"main::$_"} ) } map { $_->value // '' } grep { $_->operation eq 'Constant' } @nodes;
        $self->_job('_handlers') if defined $place{'our %main::SIG'};
        for my $name ( ( map { $graphs->{$_} ? $_ : "main::$_" } sort keys %handles ), map { ( $methods{$_} // [] )->@* } @any ) {
            $self->_give( $self->_sub_item($name), $INT );
        }
        return;
    }

    # _handlers: what %SIG has may run at any time.
    method _handlers () {
        my $any = $self->_contents( Chalk::IR::Analysis::Flow::Type->container( $place{'our %main::SIG'} ) );
        my @run = $any->leads_anywhere ? keys $graphs->%* : map { $code_at{$_} // () } $any->places;
        $self->_give( $self->_sub_item($_), $INT ) for @run;
        return $NONE;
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
        @todo          = ( 0 .. $#nodes, grep { $job[$_] } @nodes .. $#type );
        $waiting[$_]   = true for @todo;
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
            $now = $i;
            $self->_wake($i) if $i < @nodes ? $self->_look($i) : $self->_work($i);
        }
        $now = -1;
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
        $self->_write($node) if $WRITES{ $node->operation };
        return $self->_grow( $i, sub { $self->_rule($node) } ) || $added;
    }
    # _work($i) -> the same of an item that is no node.
    method _work ($i) {
        my ( $rule, @of ) = $job[$i]->@*;
        return $self->_grow( $i, sub { $self->$rule(@of) } );
    }
    # _grow($i, $rule) -> true where the rule adds to its type, or its value is found to come from somewhere else.
    method _grow ( $i, $rule ) {
        $found = undef;
        my $more  = $rule->();
        my $type  = $type[$i]->join($more);
        my $grown = $type != $type[$i];
        $type[$i] = $type;
        if ( defined $found && $found ne ( $source[$i] // '' ) ) {
            $source[$i] = $found;
            $grown = true;
        }
        return $grown;
    }
    method _job (@rule) {
        my $i = $self->_new_item;
        $job[$i]     = \@rule;
        $waiting[$i] = true;
        push @todo, $i;
        return $i;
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
        return $SCALAR unless $in isa Chalk::IR::Value;
        my $is = $self->type_of($in);
        return $is->may_be('container') ? $LIST : $is;
    }

    method _constant ($node) { return Chalk::IR::Analysis::Flow::Type->literal( $node->const_type // 'string', $node->value ) }
    method _makes ($node) {
        return $LIST if $self->_is_list($node);
        return $MAKES{ $node->operation };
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
            next unless !blessed($way) || $self->_goes_on($way);
            my $in = $node->inputs->[$k];
            $all = $all->join( $self->_ask_node($in) );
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
        return $one unless $takes->@* && !grep { $_->{type} && $_->{type}[0] !~ /\A(?:Num|Int)\z/ && !$gives->%* } $takes->@*;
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
        return $self->_input( $node, 0 )->as_object if $node->blesses;
        my $does = Chalk::Grammar::Perl::TypeLibrary::moves( $node->name );
        return $self->_contents( $self->_container( $node->inputs->[0] ) )->join($UNDEF) if $does && $does->{takes};
        return $LIST if !$is->is_none && $self->_is_list($node);
        return Chalk::Grammar::Perl::BuiltinTable::fact( $node->name, 'may_be_undef' ) ? $is->join( Chalk::IR::Analysis::Flow::Type->named('Undef') ) : $is;
    }
}

1;
