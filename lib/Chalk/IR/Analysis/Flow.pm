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
use Chalk::IR::Analysis::Flow::List;
use Chalk::IR::Analysis::Flow::Type;
use Chalk::IR::Value;
use Chalk::Regex::Groups ();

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

    field $numerals  :param = true;     # is a text that is written as a number of that number's type? (T2 tells them apart.)

    field @nodes;       # every node of the program, by its number
    field %number;      # refaddr of a node -> its number (@nodes holds the node)
    field @readers;     # by number: the numbers of the nodes whose rules read this one
    field @type;        # by number: its Flow::Type, for a value
    field @reached;     # by number: bits, for a node of control: 1 it is reached, an If's: 1 the arm where the test holds, 2 the other
    # What the program does somewhere, or code out of sight may:
    field $overloads = false;    # a class overloads an operator
    field %overloading;          # key of `use overload` -> { class -> the name of its method }
    field %constructs;           # sub => is it a constructor (_is_constructor)
    field $blesses   = false;    # a reference is blessed, after it was made
    field $ties      = false;    # a variable is tied: it need not give the same when it is read again

    # Places, see PLACES below: items of the loop, after the nodes.
    field $now = -1;    # the item whose rule is running
    field @todo;        # the items that wait to be looked at,
    field @waiting;     # ... and whether an item does
    field @asks_any;    # by which fact of the whole program: the items that saw it as it is now
    field @source;      # by item: where its value came from
    field $found;       # the source that the rule running has found
    field @job;         # by item past the nodes: its rule, with what it is of
    field @askers;      # by item: those whose rule asked for its type since it grew last
    field @home;        # by number of a node: the name of its graph
    field %place;       # name -> the number of a place
    field @in;          # by place: the array or hash it is an element of,
    field @key;         # ... and its key,
    field @some;        # ... or that this is not known
    field @elements;    # by array or hash: its elements,
    field @rests;       # ... those of them whose key is not known,
    field @from;        # ... and by such an element: the first index it may have
    field @list;        # by place: a list of values, that no operation changes the length of
    field @least;       # by list: the fewest values it was given, undef while there was none
    field @is_hash;     # by place: a hash, not an array
    field @revision;    # by array or hash: how often an element of it has grown, or come,
    field @grew;        # ... by element: at which of them it did last,
    field @watchers;    # ... and the items that want to know of the next one
    field %copied;      # "FROM TO HOW" -> the revision of the one up to which the other has its elements
    field @variable;    # by number of a node: the place it names
    field %located;     # "SUB NAME" -> the place of a `my` that a closure captures; '@NAME' -> of a shared array
    field %makers;      # sub -> the nodes that make closures of it
    field %methods;     # last part of a name -> the subs with it
    field %assigned;    # last part of a name -> the places of the names a sub was given
    field %graph_name;  # refaddr of a graph -> its name (%$graphs holds it)
    field %class_at;    # the place of a class of the program -> its name
    field $any_class = false;    # a class is not one by its name alone: its parents change, or it is named like a number
    field %code_at;     # place -> the name of the sub it is
    field %stored;      # place -> some store names it
    field %counted;     # "ARRAY INDEX": a loop goes on while the index is below the array's count
    field %path;        # the name of a path -> it
    field %one;         # "PATH PATH" -> the item that is not None if they may name one place
    field %called;      # "PATH CALL" -> the item of what the call may do to it
    field %changed;     # "PATH PHI" -> the item that is not None if the path may change on a way there
    field %between;     # by number of a memory Phi: the memory operations on the ways to it, by what they may write
    field %within;      # ... { what any of them may write, and those on the ways to the meetings there }
    field @run_of;      # by number of a memory: the run of them that it is in, one after another,
    field @nth_of;      # ... and which one of it
    field %renamed;     # the place of a package variable whose name may be made to stand for another
    field @above;       # by number of a memory: the one that every way to it comes by last,
    field @depth;       # ... and how many are above
    field %apart;       # "PATH PI" -> the item that is not None if the path has another value there than was tested
    field %doubts;      # "PATH PI" -> that item, where the two are not known to be one yet
    field @tested;      # by number of a Pi: how the places are written that may have the value
    field %version;     # "PATH PHI" -> the item that has what the path has there
    field $any_code;    # the item with each sub that a reference was taken to
    field %array;       # the source of an array -> it, whose elements are followed by position
    field %items;       # "ARRAY MEMORY" -> the item that has its list there
    field %private;     # place of a `my` array of one sub: it has no element before the first write
    field %recorded;    # place of a `my` variable that a list assignment which stands at no memory fills => its node
    field %packaged;    # by sigil: the package variables that the program mentions
    field %whole_field; # "CLASS INDEX" of each field that is an array or a hash
    field %targeted;    # by number of an element: how many stores name it
    field %writes;      # sub -> { place => it may write it }
    field %write_asked; # sub -> { place => the items that saw it does not, so far }
    field %runs_it;     # sub -> { the subs that may run it }
    field %stands_in;   # sub -> the one that has its entry in these three, for subs that run each other in a circle
    field $written = 0; # how many places all of them write
    field $share_at = 0;    # ... and at how many to look for circles again
    field %sub_item;    # sub -> an item that is not None if it may run at any time
    field $unknown;     # the place that stands for any
    field @ran;         # by number of a call: { the subs it may run }
    field %ran_item;    # ... and an item to ask for them
    field %result;      # "SUB CONTEXT" -> the item of what a call in that context gives
    field %context;     # "SUB CONTEXT" -> an item that is not None where it is called in that context
    field %takes_self;  # sub -> it has $self, which is no element of @_
    field %pairs_from;  # sub -> { the positions from which it takes its arguments as a hash }
    field %surely;      # by place of such a hash: { the keys that every call gives }
    field %lacked;      # ... { key => an item that is not None if a call may not give it }
    field %passed_as;   # the hash of arguments of a class's new -> the place of what its calls give
    field %sets_fields; # sub -> it sets the fields of a new object
    field %taken;       # by number of a memory: how many arguments were shifted off above it
    field %sites;       # sub -> { the numbers of the calls that may run it }
    field %site_item;   # ... and an item to ask for them
    field %read_early;  # variable -> _early gave it its Undef: there is no more to find
    field %run_as;      # sub -> { $ANY_CODE or $ANY_NAME => it is one that this stands for }
    field %hands_on;    # $ANY_CODE or $ANY_NAME -> the job that hands on what it is given,
    field %handed;      # ... and { what it handed on the last time: how, each => [ an argument's types ], to => { sub } }
    field $opened = false;    # code that is not read may call every sub
    field @own;         # by place: perl writes it, so two reads need not have the same
    field %made_in;     # "NODE LOOP" -> is it made in the loop?
    field $most_groups = 0;    # the most groups that a pattern of the program has; undef where one does not say
    field %body;        # loop -> its control nodes

    field %reads_only;  # "SUB N" -> 'Num' or 'Str': all that the sub does with argument N is to read it as one

    my ( $OTHERS, $ALWAYS, $STANDS, $BLESSED, $TIED, $SHIFTS ) = 1 .. 6;    # a place's other items, from its number
    my $MOVED    = 1;                                       # (in %writes: its elements move)
    my $POSITIONS = 8;                                      # (from there on a list's values share one type)
    my $PERLS    = '(perl)';                                # one of the methods that every class has, of perl's own
    # What a call runs that may run any sub which a reference was taken to, or which has a name. It is given
    # what each such call passes, and hands it on: the calls times the subs are too many.
    my $ANY_CODE = '(any code)';
    my $ANY_NAME = '(any name)';
    my $NOT_READ = '';                                      # a sub that is in no graph
    my ( $SAME, $MAY, $GONE ) = 1 .. 3;                     # _effect's answers
    my ( $EVERY, $CELL, $NAMELESS, $MAKES, $WAY ) = qw(every cell nameless element came);    # _files' words
    my $BY_ANY     = [$EVERY];
    my $BY_NO_NAME = [$NAMELESS];
    my $OF_ARRAYS  = [ $NAMELESS, $MAKES ];
    my %AGGREGATE  = map { ( $_ => true ) } qw(ArrayLiteral HashLiteral);
    my %PLACE      = map { ( $_ => true ) } qw(Subscript FieldAccess FieldInit MakeCell CellParam CellRead);
    my %HAS_SOURCE = map { ( $_ => true ) } qw(LexicalAccess EntryDef FieldAccess Subscript PostfixDeref CellRead Assign RegexCapture);
    my %MAY_GIVE_SEVERAL = map { ( $_ => true ) } qw(Call Phi TernaryExpr And Or DefinedOr Repeat Assign Slice LexicalAccess EntryDef FieldAccess PostfixDeref CellRead);
    my %WRITES     = map { ( $_ => true ) } qw(Assign EntryWrite CellWrite FieldInit MakeCell RegexSubst Transliterate Call Delete ElemRestore LocalAlias);

    my $UNDEF  = Chalk::IR::Analysis::Flow::Type->named('Undef');
    my $OBJECT = Chalk::IR::Analysis::Flow::Type->named('Blessed[Ref]');
    my $GLOB   = Chalk::IR::Analysis::Flow::Type->named('Glob');
    my $NONE   = Chalk::IR::Analysis::Flow::Type->named('None');
    my $SCALAR = Chalk::IR::Analysis::Flow::Type->named('Scalar');
    my $LIST   = Chalk::IR::Analysis::Flow::Type->named('List');
    my $TRUE   = Chalk::IR::Analysis::Flow::Type->named('True');
    my $FALSE  = Chalk::IR::Analysis::Flow::Type->named('False');
    my $INT    = Chalk::IR::Analysis::Flow::Type->named('Int');
    my $NUM    = Chalk::IR::Analysis::Flow::Type->named('Num');
    my $INF    = Chalk::IR::Analysis::Flow::Type->named('Inf');
    my $NAN    = Chalk::IR::Analysis::Flow::Type->named('NaN');
    my $STR    = Chalk::IR::Analysis::Flow::Type->named('Str');
    my $HANDLE = Chalk::IR::Analysis::Flow::Type->named('GlobRef');
    my $ANY_NUMBER = Chalk::IR::Analysis::Flow::Type->named(qw(Num Inf NaN));

    my %READ_AS    = ( Num => $ANY_NUMBER, Str => $STR );
    my $PLAIN      = Chalk::IR::Analysis::Flow::Type->named(qw(Undef Str True False Num Inf NaN));    # what has no referent
    my $ANY_LIST   = Chalk::IR::Analysis::Flow::List->any;
    my %NAMES_ARRAY = map { ( $_ => true ) } qw(LexicalAccess EntryDef FieldAccess PostfixDeref ArrayLiteral);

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
        Copy         => '_same',
        Pi           => '_proved',
        Call         => '_call',
        ArrayLiteral => '_made',
        AliasList    => '_made',
        HashLiteral  => '_made',
        AnonSub      => '_sub_made',
        ListAppend   => '_collected',
        LexicalAccess => '_name',
        EntryDef     => '_name',
        FieldAccess  => '_name',
        CellRead     => '_element_read',
        Parameter    => '_parameter',
        ArgsSource   => '_arguments',
        Wantarray    => '_wantarray',
        NewObject    => '_new_object',
        Subscript    => '_element_read',
        PostfixDeref => '_dereferenced',
        Ref          => '_reference',
        Assign       => '_assigned',
        Interpolate  => '_makes',
        Defined      => '_defined',
        Exists       => '_exists',
        Delete       => '_deleted',
        Count        => '_counted',
        Chomp        => '_trimmed',
        EnvRead      => '_env',
        Lvalue       => '_part',
        RegexMatch   => '_matched',
        Match        => '_matched',
        NotMatch     => '_matched',
        RegexCapture => '_group',
        RegexSubst   => '_substituted',
        Transliterate => '_substituted',
        RegexSubstCount => '_makes',
        TransliterateCount => '_makes',
        BacktickExpr => '_makes',
    );
    my %MAKES = ( Interpolate => ['Str'], Defined => ['Boolean'], Exists => ['Boolean'], Count => ['Int'], RegexSubstCount => [qw(Int False)],
        TransliterateCount => ['Int'], BacktickExpr => [qw(Str Undef)] );
    $MAKES{$_} = Chalk::IR::Analysis::Flow::Type->named( $MAKES{$_}->@* ) for keys %MAKES;

    # run(\%graphs) -> the analysis, finished.
    sub run ( $class, $graphs, %with ) {
        my $self = $class->new( graphs => $graphs, %with );
        $self->_number_nodes;
        $self->_find_readers;
        $self->_scan;
        $self->_find_only_read;
        $self->_solve;
        return $self;
    }

    # nodes -> every node that has a type.
    method nodes () { return grep { $_ isa Chalk::IR::Value } @nodes }

    # type_of($node) -> its Flow::Type.
    method type_of ($node) { return $type[ $number{ refaddr($node) } // die "no node of this program\n" ] // $self->_of_statement($node) }
    # _of_statement($node) -> what a statement gives whose value is used: that it was done, or undef. (A tied handle's
    # is what a method of the program gives.)
    method _of_statement ($node) {
        my $stamp = $node->stamp;
        return !$ties && $stamp && $stamp->is( 'Boolean', 'Maybe[Boolean]' ) ? $TRUE->join($FALSE)->join($UNDEF) : $SCALAR;
    }

    # stamp_all: each value has the type found for it from here on. What T1 knows for a list, an array or a hash stays
    # one: how many values there are is not what this found out.
    method stamp_all () {
        for my $i ( 0 .. $#nodes ) {
            my $node = $nodes[$i];
            next if !( $node isa Chalk::IR::Value ) || $node->operation eq 'Phi' && $node->memory;
            my $stamp = $node->stamp;
            next if $stamp && $stamp->is(qw(Array Hash Void Code Glob IO Format));
            # (an eval called for a list gives one, of no value where it died)
            next if $stamp && $stamp->is('List') && $node->operation eq 'Phi' && blessed( $node->region ) && $node->region->operation eq 'Region' && defined $node->region->eval_want;
            my $is = $type[$i] // $NONE;
            # (None is for a call that never comes back. What else no value came to is what T1 said, or any: nothing calls
            # its sub, and what is known of it is true there still)
            if ( $is->is_none && !( $node->operation eq 'Call' && $reached[$i] ) ) {
                next if $stamp && !$stamp->is(qw(Unknown None));
                $is = $self->_may_be_list($node) ? $LIST : $SCALAR;
            }
            # (B::SoN says Unknown where it does not know if there are several: that is a List)
            next if $stamp && !$stamp->is('Unknown') && ( $is->may_be('several') || $is->may_be('container') );
            $node->set_stamp( $is->may_be('several') || $is->may_be('container') ? Chalk::MOP::Type->named('List') : $is->to_stamp( $self->_objects($is) ) );
        }
        return;
    }

    # _objects($type) -> the type of each `class` that an object of it may be of, none where that is not known.
    method _objects ($is) {
        return () if !$is->may_be_an_object;
        my @of;
        for my $place ( ( $self->_classes($is) // return () )->@* ) {
            my $class = $self->_class( $class_at{$place} ) // next;
            next if !$class->is_class;
            my ( $above, @above ) = ($class);
            push @above, $above->name while $above = $above->superclass;
            push @of, Chalk::MOP::Type->object( $class->name, @above );
        }
        return @of;
    }

    # is_reached($node) -> does any run get to this node of control, or operation?
    method is_reached ($node) { return $self->_on($node) }

    # listed($call) -> what its arguments are together, by position: a Flow::List.
    method listed ($call) { return $self->_listed( $call->inputs, $call ) }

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
            $graph_name{ refaddr($graph) } = $name;
            # (from its Return backwards: turned round, what a node reads comes before it)
            for my $node ( reverse $graph->component ) {
                next if exists $number{ refaddr($node) };
                $number{ refaddr($node) } = scalar @nodes;
                push @nodes, $node;
                push @home,  $name;
            }
            # (a closure that is only called hangs off the variables it captures, and nothing reads it)
            for my $made ( map { $_->consumers->@* } grep { $_->operation eq 'MakeCell' || $_->operation eq 'CellParam' } $graph->component ) {
                next if $made->operation ne 'AnonSub';
                # (and one that it alone reads: what it only hands on to it)
                for my $node ( $made->inputs->@*, $made ) {
                    next if exists $number{ refaddr($node) };
                    $number{ refaddr($node) } = scalar @nodes;
                    push @nodes, $node;
                    push @home,  $name;
                }
            }
            my $mop = $graph->mop // next;
            for my $c ( $mop->classes ) {
                my %of = $c->overloads;
                $overloads = true if %of;
                for my $key ( sort keys %of ) { $overloading{$key}{ $c->name } = $of{$key} }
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
            $self->_new_item for 1 .. 6;
            $p;
        };
    }

    # _element($c, $key) -> the place of an element of array or hash $c; no key: of one that is not known.
    method _element ( $c, $key ) {
        return $self->_rest( $c, 0 ) if !defined $key;
        my $p = $self->_place("in $c $key");
        if ( !defined $in[$p] ) {
            $in[$p]  = $c;
            $key[$p] = $key;
            push $elements[$c]->@*, $p;
            $self->_note_growth( $c, $p );
            $self->_wake($c);
        }
        return $p;
    }
    # _rest($c, $n) -> the place of any element from index $n on.
    method _rest ( $c, $n ) {
        my $p = $self->_place("in $c $n+");
        if ( !defined $in[$p] ) {
            $in[$p]   = $c;
            $some[$p] = 1;
            $from[$p] = $n;
            push $rests[$c]->@*, $p;
            push $elements[$c]->@*, $p;
            $self->_note_growth( $c, $p );
            $self->_wake($c);
        }
        return $p;
    }

    # _nth_place($c, $n, $exact) -> the place of the value at that index of a list, or of one at it or after it.
    method _nth_place ( $c, $n, $exact ) {
        return $exact && $n < $POSITIONS ? $self->_element( $c, $n ) : $self->_rest( $c, $n < $POSITIONS ? $n : $POSITIONS );
    }
    # _rests_of($place) -> the elements of no known key that may be this one, of a known one.
    method _rests_of ($p) {
        my $c = $in[$p];
        $self->_ask($c);    # (it grows with each new element)
        return grep { !$from[$_] || $from[$_] <= $key[$p] } ( $rests[$c] // [] )->@*;
    }
    # _is_shifted($c) -> may an element of the array have been at another index before?
    method _is_shifted ($c) { return $self->_is_so( $c + $SHIFTS ) }

    # _ask($item) -> its type, for the rule that is running: it is looked at again when that grows.
    method _ask ($item) {
        return $type[$item] if $now < 0;
        # (what is written anywhere concerns nearly all: one mark for each, not a list)
        if ( $item >= $unknown && $item <= $unknown + $TIED ) {
            $asks_any[ $item - $unknown ][$now] = true;
            return $type[$item];
        }
        my $to = $askers[$item] //= [];
        push $to->@*, $now if !$to->@* || $to->[-1] != $now;
        return $type[$item];
    }
    # _is_so($item) -> is it more than None? That it is stays so.
    method _is_so ($item) { return !$type[$item]->is_none || !$self->_ask($item)->is_none }
    method _ask_node ($node) { return $node isa Chalk::IR::Value ? $self->_ask( $self->_number($node) ) : $self->_of_statement($node) }
    method _number ($node)   { return $number{ refaddr($node) } // die 'no node of this program: ' . $node->operation . "\n" }

    # _give($item, $type): it has that too.
    method _give ( $item, $more ) {
        my $is = $type[$item]->join($more);
        return if $is == $type[$item];
        $type[$item] = $is;
        $self->_note_growth( $in[$item], $item ) if defined $in[$item];
        $self->_wake($item);
        return;
    }
    # _note_growth($c, $element): it has grown, or is new. _watch($c): the rule that is running wants to know.
    method _note_growth ( $c, $p ) {
        $grew[$p] = ++$revision[$c];
        my $to = $watchers[$c] // return;
        $watchers[$c] = undef;
        $self->_wake_all($to->@*);
        return;
    }
    method _watch ($c) {
        my $to = $watchers[$c] //= [];
        push $to->@*, $now if $now >= 0 && ( !$to->@* || $to->[-1] != $now );
        return $revision[$c] // 0;
    }
    method _wake ($item) {
        if ( $item >= $unknown && $item <= $unknown + $TIED ) {
            my $by = $asks_any[ $item - $unknown ] // return;
            $asks_any[ $item - $unknown ] = undef;
            $self->_wake_all( grep { $by->[$_] } 0 .. $by->$#* );
            return;
        }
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
        return $is->join( $self->_ask($c) ) if $some[$p] || $self->_is_shifted($c);
        $is = $is->join( $self->_ask($_) ) for $self->_rests_of($p);
        return $is;
    }
    # _any_time($place) -> what may be written there at any time, or a tie gives.
    method _any_time ($p) {
        my $is = $self->_ask( $p + $ALWAYS )->join( $self->_ask( $unknown + $ALWAYS ) );
        $is = $is->join( $self->_of_tie('FETCH') ) if $ties && grep { $self->_is_so( $_ + $TIED ) } $p, $unknown, $in[$p] // ();
        my $c  = $in[$p] // return $is;
        return $is->join( $self->_ask( $c + $ALWAYS ) ) if $some[$p] || $self->_is_shifted($c);
        $is = $is->join( $self->_ask( $_ + $ALWAYS ) ) for $self->_rests_of($p);
        return $is;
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
            elsif ( $op eq 'ArgsSource' )    { $self->_place("args $home[$i]") }
            elsif ( $op eq 'RegexCapture' )  { $self->_place( 'group ' . $self->_number( _itself( $node->inputs->[0] ) ) . ' ' . $node->n ) }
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
            return map { $self->_element_places( $_, $name ) } $of->places;
        }
        if ( $op eq 'Slice' ) {
            my $of = $self->_container( $node->inputs->[-1] );
            return $unknown if $of->leads_anywhere;
            return map { $self->_element_places( $_, undef ) } $of->places;
        }
        # (a sub that is a variable gives the variable)
        return $unknown if $op eq 'Call';
        if ( $op eq 'PostfixDeref' ) {
            my $of = $self->_ask_node( $node->inputs->[0] );
            return $unknown if $of->leads_anywhere && !$of->is_none;
            return ( $of->places, $self->_by_text($node) );
        }
        my $p = $self->_variable($node);
        return ( $p, $self->_ask( $p + $STANDS )->places );
    }

    # _element_places($c, $key) -> the element, and the variables that it stands for in a list.
    method _element_places ( $c, $key ) {
        my $p = $self->_element( $c, $key );
        return ( $p, $self->_ask( $c + $STANDS )->places ) if !defined $key || $self->_is_shifted($c);
        return ( $p, map { $self->_ask( $_ + $STANDS )->places } $p, $self->_rests_of($p) );
    }

    # _container($node) -> the arrays and hashes that an operand is, or leads to.
    method _container ($node) {
        return Chalk::IR::Analysis::Flow::Type->container( $self->_place('our %main::ENV') ) if $self->_is_env($node);
        my $is = $self->_ask_node($node);
        return $is->as_container if !$is->may_be('several');
        # (a list that only its elements are read of is an array of its values)
        my $c = $self->_variable($node);
        $list[$c] = true;
        my $laid = $self->_laid( [$node], $node ) // return $NONE;
        $self->_lay( $c, $laid, lends => true );
        return Chalk::IR::Analysis::Flow::Type->container($c);
    }
    # _is_env($node) -> is it how B::SoN names %ENV where an element of it may be written?
    method _is_env ($node) { return $node->operation eq 'Constant' && ( $node->value // '' ) eq 'main::ENV' }

    # _env($node) -> what a variable of the environment has, if it is there.
    method _env ($) { return Chalk::IR::Analysis::Flow::Type->named( Chalk::Grammar::Perl::TypeLibrary::filled('%ENV')->@*, 'Undef' ) }

    # _part($node): a part of a string, or an array's last index, that has another name for a time: it may be written by that.
    method _part ($node) {
        my $sub = $home[ $self->_number($node) ];
        my $of  = $node->inputs->[0];
        if ( $node->inputs->@* > 1 ) {    # (a part of a string)
            for my $p ( $self->_places_of($of) ) {
                $self->_put( $p, $STR, $sub );
                $self->_give( $p + $ALWAYS, $STR );
            }
            return $SCALAR;
        }
        # (each element may be gone, or be another once the array has grown again)
        for my $c ( $self->_containers( $self->_container($of) ) ) {
            $self->_fill( [$c], $UNDEF, $sub );
            $self->_give( $c + $ALWAYS, $self->_contents( Chalk::IR::Analysis::Flow::Type->container($c) ) );
            $self->_shorter( $c, 0 ) if $list[$c];
        }
        return $SCALAR;
    }

    # _by_text($deref) -> the variables that it may name where text is no error: each of the program's, and those it does not mention.
    # shortcut: an element of an array or a hash named so stops T2 with a message, and is None here; add it when T2 runs it
    method _by_text ($deref) {
        return () if $deref->strict || !defined $deref->line || !$self->_ask_node( $deref->inputs->[0] )->may_be( 'Str', 'DualVar' );
        return ( ( $packaged{ $deref->sigil } // [] )->@*, $self->_place( 'our ' . $deref->sigil ) );
    }

    # _key($element, $by) -> a constant key as perl makes a string of it, an index as a whole number, or undef:
    # an index from the end is another element after a push.
    method _key ( $element, $by ) {
        $by = $by->inputs->[0] while $by->operation eq 'Coerce';
        return if $by->operation ne 'Constant' || $uncertain && $uncertain == $by;
        my $name = $by->value // '';
        return $name if ( $element->kind // '' ) ne 'array';
        return unless $name =~ /\A([0-9]+)(?:\.[0-9]*)?\z/;
        my $n = 0 + $1;
        return $n if $element->operation ne 'Subscript' || $element->inputs->[0]->operation ne 'ArgsSource';
        my $gone = $self->_gone_at($element) // return;
        return $n + $gone;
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
        my @to = ( $stands_in{$sub} // $sub );
        while ( defined( my $s = shift @to ) ) {
            next if $writes{$s}{$what}++;
            $written++;
            push @to, keys( ( $runs_it{$s} // {} )->%* );
            my $waiting = delete $write_asked{$s}{$what} // next;
            $self->_wake_all( $waiting->@* );
        }
        return;
    }
    method _may_write ( $sub, $what ) {
        my $s = $stands_in{$sub} // $sub;
        return true if $writes{$s}{$what};
        push $write_asked{$s}{$what}->@*, $now;
        return false;
    }
    # _runs($sub, $other): the one may run the other.
    method _runs ( $sub, $other ) {
        $self->_give( $self->_sub_item($other), $INT ) if $self->_is_so( $self->_sub_item($sub) );
        my ( $by, $of ) = ( $stands_in{$sub} // $sub, $stands_in{$other} // $other );
        return if $by eq $of || $runs_it{$of}{$by}++;
        $self->_writes( $by, $_ ) for keys( ( $writes{$of} // {} )->%* );
        $self->_share if $written >= $share_at;
        return;
    }
    # _share: subs that run each other in a circle write the same, so one has the entry of all. (A copy for each took
    # gigabytes of a program as large as this compiler.) Every write has been handed on by now: the copies are equal.
    method _share () {
        for my $circle ( $self->_circles->@* ) {
            my ( $one, @others ) = $circle->@*;
            for my $s (@others) {
                $stands_in{$s} = $one;
                $written -= keys( ( delete $writes{$s} // {} )->%* );
                my $asked = delete $write_asked{$s} // {};
                for my $what ( keys $asked->%* ) { push $write_asked{$one}{$what}->@*, $asked->{$what}->@* }
                my $by = delete $runs_it{$s} // {};
                for my $caller ( keys $by->%* ) { $runs_it{$one}{$caller} = 1 }
            }
        }
        # (whoever was named by one that has no entry any more)
        for my $s ( keys %stands_in ) { $stands_in{$s} = $stands_in{ $stands_in{$s} } // $stands_in{$s} }
        for my $s ( keys %runs_it ) {
            my %by = map { ( ( $stands_in{$_} // $_ ) => 1 ) } keys $runs_it{$s}->%*;
            delete $by{$s};
            $runs_it{$s} = \%by;
        }
        $share_at = $written + ( $written < 50_000 ? $written : 50_000 );
        return;
    }
    # _circles -> [ [ subs that each may run all of ], ... ], but for a sub alone: Kosaraju's two walks.
    method _circles () {
        my ( %runs, %seen, @left );
        for my $s ( keys %runs_it ) {
            for my $by ( keys $runs_it{$s}->%* ) { push $runs{$by}->@*, $s }
        }
        for my $start ( sort keys %runs_it ) {
            next if $seen{$start}++;
            my @way = ( { at => $start, next => [ keys $runs_it{$start}->%* ] } );
            while (@way) {
                my $here = $way[-1];
                my $by   = pop $here->{next}->@*;
                if ( !defined $by ) { push @left, $here->{at}; pop @way }
                elsif ( !$seen{$by}++ ) { push @way, { at => $by, next => [ keys( ( $runs_it{$by} // {} )->%* ) ] } }
            }
        }
        my ( %taken, @circles );
        for my $start ( reverse @left ) {
            next if $taken{$start}++;
            my @circle = ($start);
            my @look   = ($start);
            while (@look) {
                my $s = pop @look;
                for my $other ( ( $runs{$s} // [] )->@* ) {
                    next if $taken{$other}++;
                    push @circle, $other;
                    push @look,   $other;
                }
            }
            push @circles, \@circle if @circle > 1;
        }
        return \@circles;
    }
    # _sub_item($sub) -> an item that is not None where the sub may run at any time.
    method _sub_item ($sub) { return $sub_item{$sub} //= $self->_new_item }

    # _blocks($node) -> [ the blocks of code in the pattern that it matches ], each a sub of the program.
    method _blocks ($node) { return $node->can('code_bodies') ? $node->code_bodies // [] : [] }

    # _subs($call) -> [ the subs of the program that a call may run, and $NOT_READ where it may run another ].
    method _subs ($call) {
        my $kind = $call->dispatch_kind // '';
        my @of;
        if ( $kind eq 'indirect' ) {
            my $by = $self->_input( $call, 0 );
            push @of, $self->_code_of($by)->@*;
            # (a glob is called as the sub of its name)
            # shortcut: text called as a name, without strict refs, stops T2 with a message; count it when T2 runs it
            push @of, grep { $_ ne $PERLS } $self->_named_subs->@* if $by->may_be('Glob') && !$by->leads_anywhere;
        }
        elsif ( $kind eq 'dynamic_method' ) {
            # (the name of any package may stand before that of the method)
            my $by = $self->_input( $call, 1 );
            push @of, $self->_code_of($by)->@*;
            push @of, $ANY_NAME if $by->may_be('Str');
            push @of, $NOT_READ if !$whole;
        }
        elsif ( $kind eq 'builtin' ) {
            push @of, $call->sort_cmp_body if defined $call->sort_cmp_body;
            push @of, $NOT_READ            if $call->runs_a_file;
        }
        elsif ( $kind eq 'direct' ) {
            my $given = $place{ 'our &' . $call->name };
            @of = $self->_code_of( $self->_ask($given) )->@* if defined $given;
            my $own = $call->target && $call->target->can('graph') && $call->target->graph ? $graph_name{ refaddr( $call->target->graph ) } : undef;
            push @of, $own // $call->name if defined $own || $graphs->{ $call->name };
            # (one that the program assigns may not be there yet: perl runs the AUTOLOAD of its package)
            my $instead = $call->name =~ s/[^:]*\z/AUTOLOAD/r;
            push @of, $instead if defined $given && !defined $own && !$graphs->{ $call->name } && $graphs->{$instead};
            push @of, $NOT_READ   if !@of && !defined $given && !$call->xs;
        }
        elsif ( $kind eq 'method' ) {
            my $found = $self->_found($call);
            return $found if $found;
            my $name  = $call->name =~ s/.*:://sr;
            my @given = ( $assigned{$name} // [] )->@*;
            for my $p (@given) { push @of, $self->_code_of( $self->_ask($p) )->@* }
            push @of, ( $methods{$name} // [] )->@*;
            push @of, ( $methods{AUTOLOAD} // [] )->@*;
            push @of, $NOT_READ if !$whole;
        }
        else { push @of, $NOT_READ }
        return \@of;
    }
    # _classes($type) -> [ the classes, by their places, that a value may be of or name ], undef where it may be any.
    method _classes ($is) {
        return if $any_class || !$whole || $is->names_any_class || $is->leads_anywhere || !$self->_ask( $unknown + $BLESSED )->is_none;
        my %of = map { ( $_ => true ) } $is->classes;
        for my $p ( $is->places ) {
            my $by = $self->_ask( $p + $BLESSED );
            return if $by->names_any_class;
            $of{$_} = true for $by->classes;
        }
        return [ sort { $a <=> $b } keys %of ];
    }
    # _receiver($call) -> what a method is called on. (a class's new that B::SoN knows names its class apart)
    method _receiver ($call) {
        return $self->_input( $call, 0 ) if !$self->_names_its_class($call);
        return $STR->naming( $self->_class_place( $call->class_name // '' ) // () );
    }
    method _names_its_class ($call) {
        return true if !$call->has_receiver;
        # (a new with no arguments has not even the class among its operands; one of a list has it first)
        return false if $call->inputs->@*;
        my $class = $self->_class( $call->class_name // return false ) // return false;
        return $class->constructor && $call->name eq 'new' ? true : false;
    }
    # _classes_called($call) -> the same for what a method is called on. An object that a constructor just made, as in
    # K->new->m, has the class that this call of it names, and not each that the constructor makes objects of.
    # shortcut: only an object that no variable held; one in a variable has all the classes of its place
    method _classes_called ($call) {
        my $new = $call->inputs->[0];
        if ( blessed($new) && $new->operation eq 'Call' && ( $new->dispatch_kind // '' ) eq 'method' && $call->has_receiver ) {
            my $by   = $self->_receiver($new);
            my $subs = $self->_found($new);
            return $self->_classes($by)
                if $subs && $by->if_ref->is_none && !$by->may_be( 'Undef', 'Glob' ) && !grep { !$self->_is_constructor($_) } $subs->@*;
        }
        return $self->_classes( $self->_receiver($call) );
    }
    # _is_constructor($sub) -> is all it returns a new container, blessed there into its first argument as it was given?
    method _is_constructor ($sub) {
        if ( !defined $constructs{$sub} ) {
            my ( $own, $other ) = ( 0, 0 );
            if ( my $graph = $graphs->{$sub} ) {
                for my $return ( $graph->returns->@* ) {
                    next if $return->operation ne 'Return';
                    if ( $self->_makes_its_own( $return->value ) ) { $own++ }
                    else                                           { $other++ }
                }
            }
            $constructs{$sub} = $own && !$other ? true : false;
        }
        return $constructs{$sub};
    }
    method _makes_its_own ($of) {
        return false if !blessed($of) || $of->operation ne 'Call' || !$of->blesses;
        my ( $new, $class ) = $of->inputs->@*;
        return false if !blessed($class) || $new->operation ne 'HashLiteral' && $new->operation ne 'ArrayLiteral';
        return $class->index == 0 if $class->operation eq 'Parameter';
        return $self->_shifts_args($class) && ( $self->_gone_at($class) // 1 ) == 0;
    }
    # _found($call) -> [ the subs that a method call runs, by the class of what it is called on ], or undef where that
    # is not known.
    method _found ($call) {
        my $name = $call->name;
        my $on   = $self->_receiver($call);
        return [] if $on->is_none;
        my ( $from, $method ) = $name =~ /\A(.*)::([^:]+)\z/s ? ( $1, $2 ) : ( undef, $name );
        # (one in UNIVERSAL is every class's, also of those that no name here is of)
        # (P::SUPER::m looks above P, and P::next::method::m past P in the order of the object's class)
        my ( $in, $how ) = defined $from && $from =~ /\A(?:(.*)::)?(SUPER|next::method)\z/s ? ( $1 // $call->site_package, $2 ) : ();
        return if $graphs->{"UNIVERSAL::$method"} || $assigned{$method} || $methods{AUTOLOAD} || defined $from && !defined $how;
        my $above = defined $how && $how eq 'SUPER';
        my @class;
        if ($above) { @class = ($in) }
        else        { @class = map { $class_at{$_} } ( $self->_classes_called($call) // return )->@* }
        my %run;
        for my $class (@class) {
            my $sub = defined $how ? $self->_find_after( $class, $in, $above, $method ) : $self->_find( $class, $method );
            return if !defined $sub && !$self->_is_universal($method);
            $run{$sub} = true if defined $sub;
        }
        return [ sort keys %run ];
    }
    method _is_universal ($name) { return !$methods{$name} && Chalk::Grammar::Perl::TypeLibrary::universal($name) ? true : false }
    method _class ($name) {
        my ($any) = values $graphs->%*;
        return $any->mop ? $any->mop->for_class($name) : undef;
    }
    # _find($class, $method) -> the sub, in it or the classes above it; undef where none is seen.
    method _find ( $name, $method ) {
        my $class = $self->_class($name) // return;
        return $self->_first_in( $class->order, $method );
    }
    # _find_after($class, $in, $above, $method) -> the same past the class $in: in its own order ($above, a SUPER) or in
    # the C3 order of the class of the object.
    method _find_after ( $name, $in, $above, $method ) {
        my $class = $self->_class($name) // return;
        my @order = ( $above ? $class->order : $class->c3_order )->@*;
        while (@order) {
            my $at = shift @order;
            return if !defined $at;
            return $self->_first_in( \@order, $method ) if $at eq $in;
        }
        return;
    }
    # _first_in([ class names ], $method) -> the sub that the first of them has; undef where none has, or one is not known.
    method _first_in ( $order, $method ) {
        for my $at ( $order->@* ) {
            return if !defined $at;
            my $class = $self->_class($at) // return;
            my $sub   = "${at}::$method";
            return $sub if $graphs->{$sub};
            # (one it imports has the graph of the sub it is, under that one's name)
            for my $own ( grep { $_->name eq $method } $class->subs ) {
                my $graph = refaddr( $own->graph );
                for my $known ( sort keys $graphs->%* ) { return $known if refaddr( $graphs->{$known} ) == $graph }
            }
            return $NOT_READ if $class->knows_symbols && $class->has_symbol($method);
        }
        return;
    }
    # _class_place($name) -> the place that stands for a class of the program, by its name; undef for another name.
    method _class_place ($name) {
        $name =~ s/\A(?:main)?::(?=.)//;
        return $place{"class $name"};
    }

    # _code_of($type) -> [ the subs that a reference to code may lead to ].
    # _named_subs -> [ each sub that a method call by a name that is not known may run ].
    method _named_subs () {
        my @given = map { $self->_code_of( $self->_ask($_) )->@* } map { $assigned{$_}->@* } sort keys %assigned;
        # (those that B::SoN names itself have no name in the program)
        return [ $PERLS, @given, grep { !/::__(?:(?:ANON|PROGRAM|SORTCMP)__|INITFIELDS\z|(?:ADJUST|DEFAULT)_[0-9]+\z)/ } sort keys $graphs->%* ];
    }
    method _code_of ($code) {
        return [$NOT_READ] if $code->leads_anywhere && !$whole;
        # (all of the program is read, so it is one that something in it took a reference to)
        return [$ANY_CODE] if $code->leads_anywhere;
        # (perl dies of a reference to anything else, but an object may overload the call)
        my @of = map { $code_at{$_} // ( $overloads ? $NOT_READ : () ) } $code->places;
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
        return $self->_source( $node->inputs->[0] ) if $op eq 'Pi' || $op eq 'Coerce' && !$overloads;
        if ( $op eq 'Phi' ) {
            my %in = map { ( refaddr($_) => $_ ) } grep { blessed($_) && $_ != $node } $node->inputs->@*;
            return $self->_source( values %in ) if keys %in == 1;
        }
        my $i = $self->_number($node);
        # (`$h->{k} //= {}` where it has a value is no other value)
        return $self->_source( $node->inputs->[0] ) if $op eq 'DefinedOr' && !$self->_input( $node, 0 )->may_be('Undef');
        return "n$i" unless $HAS_SOURCE{$op};
        $self->_ask($i);
        return $source[$i];
    }
    # _base($node) -> the source of the array or hash that it is, or leads to.
    method _base ($node) {
        my $op = $node->operation;
        return 'v' . $self->_place('our %main::ENV') if $self->_is_env($node);
        return 'v' . $self->_variable($node) if $op eq 'EntryDef' || $op eq 'FieldAccess' || $op eq 'LexicalAccess' && $node->sigil ne '$';
        return $self->_base( $node->inputs->[0] ) if $op eq 'PostfixDeref' && $node->sigil ne '$' || $op eq 'Ref' && $node->inputs->[0] isa Chalk::IR::Value && $self->_is_aggregate( $node->inputs->[0] );
        return $self->_source($node);
    }
    method _is_aggregate ($node) { my $t = $node->stamp; return $t && ( $t->is('Array') || $t->is('Hash') || $t->is('List') ) ? true : false }

    # _path($node) -> { id, at: the item that has its places, key: a constant one }, or undef while a part is not known.
    method _path ($node) {
        my $op = $node->operation;
        # (what a reference that is made on the spot leads to is what it was made to)
        my $to = $self->_made_to($node);
        return $self->_path($to) if $to;
        my ( $id, $key, $arg, @parts );
        if ( $op eq 'Subscript' ) {
            my ( $base, $by ) = $node->inputs->@*;
            @parts = ( $self->_base($base), $self->_source($by) );
            return if !defined $parts[0] || !defined $parts[1];
            $id  = "$parts[0]\[$parts[1]";
            $key = $self->_key( $node, $by );
            # (an argument is named by its place in the call, whatever was shifted off since)
            $arg = defined $key && $base->operation eq 'ArgsSource';
            $id  = "$parts[0]\[a$key" if $arg;
        }
        elsif ( $op eq 'Slice' ) {
            @parts = ( $self->_base( $node->inputs->[-1] ) );
            return if !defined $parts[0];
            $id = "$parts[0]\[/" . $self->_number($node);
        }
        elsif ( $op eq 'PostfixDeref' ) {
            @parts = ( $self->_source( $node->inputs->[0] ) );
            return if !defined $parts[0];
            $id = "\$$parts[0]";
        }
        else {
            my @at = $self->_places_of($node);
            return unless @at;
            $id = @at == 1 ? "v$at[0]" : 'V' . $self->_variable($node);
        }
        my $path = $path{$id} //= { id => scalar keys %path, shape => $self->_shape($node), at => $self->_new_item, key => $key, arg => $arg, base => $parts[0], parts => \@parts, 
            counted => $op eq 'Subscript' && $counted{ join ' ', map { $self->_number($_) } $node->inputs->@* },
        };
        # (an index that may be from the end is another element once the array has another length)
        $path->{from_end} = !defined $key && !$path->{counted} if ( $op eq 'Subscript' || $op eq 'Slice' ) && ( $node->kind // '' ) eq 'array';
        my @at = $self->_places_of($node);
        $self->_give( $path->{at}, ( grep { $_ == $unknown } @at ) ? $SCALAR->as_container : Chalk::IR::Analysis::Flow::Type->container(@at) );
        return $path;
    }

    # _read($node) -> what a read has; and its source is known then.
    method _read ($node) {
        my $path = $self->_path($node) // return $NONE;
        my ( $is, $from ) = $self->_version( $path, $node->mem_in, $home[ $self->_number($node) ] )->@*;
        my @at;
        if ( defined $path->{base} ) {
            my $at = $self->_ask( $path->{at} );
            @at = $at->places;
            @at = ($unknown) if $at->leads_anywhere;
        }
        else {
            my $more = $self->_ask( $path->{any_time} //= $self->_job( '_of_any_time', $path ) );
            $is   = $is->join($more);
            $from = undef if !$more->is_none;
        }
        for my $p (@at) {
            my $more = $self->_any_time($p);
            next if $more->is_none;
            $is   = $is->join($more);
            $from = undef;
        }
        for my $p ( grep { $own[ $in[$_] // $_ ] } @at ) {
            $from = undef;
            $is   = $is->join( $self->_ask($p) );
        }
        $found = $from // 'n' . $self->_number($node) unless $is->is_none;
        my $list = $node->operation eq 'Subscript' ? $self->_list_read($node) : undef;
        # (a hash whose list is picked from by number gives a key or a value)
        $is = $is->join($STR) if !$list && !$is->is_none && $self->_is_of_array($node) && grep { $is_hash[$_] } $self->_container( $node->inputs->[0] )->places;
        return !$list ? $is : $list->is_none ? $NONE : $list->value( $path->{key} );
    }
    # _list_read($element) -> the list of its array there, where its index is one of a position and the list is known,
    # or none while there is no answer.
    method _list_read ($node) {
        return if ( $node->kind // '' ) ne 'array' || !blessed( $node->mem_in );
        my $n = $self->_key( $node, $node->inputs->[1] ) // return;
        return if $n >= $POSITIONS || $node->inputs->[0]->operation eq 'ArgsSource';
        my $array = $self->_array( $node->inputs->[0] ) // return Chalk::IR::Analysis::Flow::List->none;
        my $list = $self->_items( $array, $node->mem_in, $home[ $self->_number($node) ] );
        return $list->is_known || $list->is_none ? $list : undef;
    }

    # --- ARRAYS BY POSITION: from a use back to the last whole list, and what was done to it since ------------
    #
    # An array is named as a path is, by its source, so an operation on `@$r` is known to be one on the array
    # that `$q` leads to as well. Its list at a point is what the operation before made of the one above that.

    # _array($node) -> { id, base, at: the item that has its places }, or undef while its source is not known.
    method _array ($node) {
        my $base = $self->_base($node) // return;
        my $array = $array{$base} //= { id => "\@$base", base => $base, at => $self->_new_item, parts => [$base] };
        $self->_give( $array->{at}, $self->_container($node) );
        return $array;
    }
    # _items($array, $memory, $sub) -> its Flow::List there.
    method _items ( $array, $m, $sub ) {
        return $ANY_LIST if $self->_is_loose($array);
        while ( blessed( $m = $self->_last_that( $OF_ARRAYS, $m ) ) && $m->operation ne 'MemStart' ) {
            my $name = "$array->{id} " . $self->_number($m);
            if ( $m->operation eq 'Phi' ) {
                # (of two arms, the list before them may be that of neither: it is not read while it is not known that one changes it)
                if ( !$self->_may_change( $array, $OF_ARRAYS, $m ) || $m->region->operation eq 'Loop' && !$self->_is_so( $changed{$name} //= $self->_job( '_array_change', $array, $m ) ) ) {
                    $m = $self->_above($m);
                    next;
                }
                return $self->_ask( $items{$name} //= $self->_list_job( '_items_meet', $array, $m ) );
            }
            return $self->_ask( $items{$name} //= $self->_list_job( '_items_tested', $array, $m, $sub ) ) if $m->operation eq 'Pi' && $self->_tests_element( $array, $m );
            return $self->_ask( $items{$name} //= $self->_list_job( '_items_after', $array, $m ) ) if $self->_done( $array, $m )->@*;
            $m = $m->mem_in;
        }
        return $self->_items_at_first( $array, $sub );
    }
    method _list_job (@rule) {
        my $i = $self->_job(@rule);
        $type[$i] = Chalk::IR::Analysis::Flow::List->none;
        return $i;
    }
    # _is_loose($array) -> may its elements change where nothing says so, or be other variables?
    method _is_loose ($array) {
        my $at = $self->_ask( $array->{at} );
        return true if $self->_is_so( $unknown + $ALWAYS ) || $ties && $self->_is_so( $unknown + $TIED );
        for my $c ( $at->places ) {
            return true if $is_hash[$c] || $list[$c] || $own[$c];
            for my $why ( $ALWAYS, $STANDS, $TIED ) { return true if $self->_is_so( $c + $why ) }
        }
        return false;
    }
    # _items_at_first($array, $sub) -> its list where nothing has been done to it: a `my` has none, `[...]` its own.
    method _items_at_first ( $array, $sub ) {
        my ( $kind, $i ) = $array->{base} =~ /\A([vn])([0-9]+)\z/ or return $ANY_LIST;
        return $private{$i} && !defined $recorded{$i} ? Chalk::IR::Analysis::Flow::List->of( 0, [], $NONE ) : $ANY_LIST if $kind eq 'v';
        return $home[$i] eq $sub ? $self->_items_made( $nodes[$i] ) : $ANY_LIST;
    }
    # _items_made($node) -> the list of `[...]`, or of the one of two that a choice takes.
    method _items_made ($made) {
        return $self->_listed( $made->inputs, $made ) if $made->operation eq 'ArrayLiteral';
        return $ANY_LIST                              if $made->operation ne 'TernaryExpr';
        my $arms = $self->_arms( $made->inputs->[0] );
        my $list = Chalk::IR::Analysis::Flow::List->none;
        for my $k ( 1, 2 ) { $list = $list->join( $self->_items_made( $made->inputs->[$k] ) ) if $arms & $k }
        return $list;
    }
    # _listed(\@operands, $node) -> the list that they give it.
    method _listed ( $operands, $of ) {
        my $laid = $self->_laid( $operands, $of ) // return Chalk::IR::Analysis::Flow::List->none;
        my $all = Chalk::IR::Analysis::Flow::List->of( 0, [], $NONE );
        for my $part ( $laid->{parts}->@* ) { $all = $all->then( $self->_part_list($part) ) }
        return $all;
    }
    method _part_list ($part) {
        return $part->{list} if $part->{list};
        return Chalk::IR::Analysis::Flow::List->of( 1, [ $part->{is} ], $NONE ) if !$part->{many};
        my $is   = $part->{is};
        my $has  = $self->_fewest($is) - ( $part->{gone} // $POSITIONS );
        my $sure = $has > $POSITIONS ? $POSITIONS : $has < 0 ? 0 : $has;
        # (an array has its positions in a list of its own, if that is known; a hash has none)
        if ( !defined $part->{gone} || $is->may_be('several') || $is->leads_anywhere || grep { !$list[$_] || $self->_is_shifted($_) && $part->{node}->operation ne 'ArgsSource' } $is->places ) {
            my $each = $self->_each( $part->{node} );
            my @there = map { $each } 1 .. $sure;
            return Chalk::IR::Analysis::Flow::List->of( $sure, \@there, $each );
        }
        my @at = map { $self->_at( $part, $_ ) } 0 .. $POSITIONS - 1;
        pop @at while @at && $at[-1]->is_none;
        # (what every such list has, will come)
        return Chalk::IR::Analysis::Flow::List->none if @at < $sure;
        return Chalk::IR::Analysis::Flow::List->of( $sure, \@at, $self->_at( $part, $POSITIONS ) );
    }
    # _list_of($operand, $node) -> the list of an array among the operands of a node; undef where it is not known,
    # and one that is none while there is no answer.
    method _list_of ( $node, $of ) {
        return if $uncertain && $uncertain == $node || !$NAMES_ARRAY{ $node->operation };
        # (_container asks for the list of what is only known to be one)
        my $is = $self->_ask_node($node);
        return if $is->may_be('several');
        return if $self->_container($node)->is_none;
        return if ( $node->can('sigil') ? $node->sigil : '@' ) ne '@' || $node->operation eq 'ArrayLiteral' && !defined $node->symbol;
        my $array = $self->_array($node) // return Chalk::IR::Analysis::Flow::List->none;
        my $sub   = $home[ $self->_number($of) ];
        my $m     = $node->mem_in // $of->mem_in;
        # (what is read at no memory is as it was made)
        if ( !blessed($m) ) { return $node->operation eq 'ArrayLiteral' && !$self->_is_loose($array) ? $self->_items_at_first( $array, $sub ) : undef }
        my $list = $self->_items( $array, $m, $sub );
        # (its elements were picked at the one, and are read at the other)
        if ( blessed( $of->mem_in ) && $of->mem_in != $m && $list->is_known ) {
            my $now = $self->_items( $array, $of->mem_in, $sub );
            $list = $list->touched( $self->_contents( $self->_container($node) ) ) if $now != $list;
        }
        return $list->is_known || $list->is_none ? $list : undef;
    }

    # _done($array, $m) -> [ [ what, with ], ... ]: what an operation does to its list, in the names of List's
    # methods, `is` for a new one, `any` where it is not known then, and `later` while there is no answer.
    method _done ( $array, $m ) {
        my $op = $m->operation;
        return [] if $op eq 'Pi';
        my @did;
        for my $w ( $self->_written($m) ) {
            my ( $named, $has, undef, $maybe ) = $w->@*;
            my $target = $self->_made_to($named) // $named;
            if ( $target->operation eq 'Subscript' && ( $target->kind // '' ) eq 'array' ) {
                my $base = $self->_base( $target->inputs->[0] ) // return [ ['later'] ];
                next if $self->_are_two( $base, $array->{base} );
                if ( $base eq $array->{base} ) {
                    my $n = $self->_key( $target, $target->inputs->[1] );
                    if ( !defined $n ) {
                        # (the turn of a foreach is at an element that is there)
                        my $path = $self->_path($target) // return [ ['later'] ];
                        return [ ['any'] ] if !$path->{counted};
                        push @did, [ 'touched', undef, $has ];
                        next;
                    }
                    return [ ['any'] ] if $n >= $POSITIONS;
                    if ( $target != $named ) {
                        my $now = $self->_index_now( $array, $n, _untested( $named->inputs->[0] ), $m );
                        return [ ['any'] ]   if !defined $now;
                        return [ ['later'] ] if $now eq 'later';
                        next if $now < 0;
                        $n = $now;
                    }
                    elsif ( !$self->_is_there_still( $array, $target, $m ) ) { return [ ['any'] ] }
                    push @did, [ $maybe ? 'maybe' : 'with', $n, $has ];
                    next;
                }
            }
            my $path = $self->_path($target) // return [ ['later'] ];
            return [ ['any'] ] if $self->_is_in( $path, $self->_ask( $array->{at} ) );
        }
        if ( $op eq 'Assign' || $op eq 'EntryWrite' ) {
            my @in    = $m->inputs->@*;
            my $many  = $op eq 'Assign' && defined $m->targets;
            my @value = splice @in, $many ? $m->targets : 1;
            my $taken = false;
            for my $k ( 0 .. $#in ) {
                next if !$self->_is_whole_target( $in[$k] );
                my $is = $self->_is_it( $array, $in[$k] );
                return [ [$is] ] if $is eq 'later' || $is eq 'any';
                if ( $is eq 'no' ) { $taken = true; next }
                return [ ['any'] ] if $op eq 'EntryWrite' && $m->binds;
                # (the one before it takes all there is)
                if ($taken) { push @did, [ 'is', Chalk::IR::Analysis::Flow::List->of( 0, [], $NONE ) ]; last }
                my $slot = $self->_slot( \@in, $k ) // return [ ['any'] ];
                my $list = $self->_listed( \@value, $m );
                $list = $list->without_first for 1 .. $slot;
                push @did, [ 'is', $list ];
                last;
            }
            return \@did;
        }
        if ( $op eq 'Ref' || $op eq 'ArrayLiteral' ) { return $self->_makes_elements( $array, $m, 'reaching' ) }
        if ( $op eq 'Delete' || $op eq 'ElemRestore' ) {
            my $is = $self->_is_it( $array, $m->inputs->[0] );
            return $is eq 'no' ? [] : [ [ $is eq 'yes' ? 'any' : $is ] ];
        }
        return \@did if $op ne 'Call' && !$self->_blocks($m)->@*;
        if ( $op eq 'Call' && $m->is_builtin && $m->inputs->@* && ( $self->_moves($m) || $m->writes_first_argument && !$self->_is_place( $m->inputs->[0] ) ) ) {
            my $is = $self->_is_it( $array, $m->inputs->[0] );
            return [ [$is] ] if $is eq 'later' || $is eq 'any';
            if ( $is eq 'yes' ) {
                return [ [ 'is', Chalk::IR::Analysis::Flow::List->of( 0, [], $NONE ) ] ] if ( $self->_moves($m) // {} )->{empties};
                my $how = $m->builtin_kind // '';
                return [ ['without_first'] ] if $how eq 'takes_first';
                return [ ['without_last'] ]  if $how eq 'takes_last';
                return [ ['any'] ]           if $how !~ /\Aadds_/;
                my @more = $m->inputs->@*;
                shift @more;
                return [ [ $how eq 'adds_last' ? 'then' : 'after', $self->_listed( \@more, $m ) ] ];
            }
        }
        my $run = $self->_ran($m);
        return \@did if !$run->@*;
        return [ ['any'] ] if $self->_ask( $array->{at} )->leads_anywhere || $self->_is_so( $called{ join "\n", $array->{id}, $run->@* } //= $self->_job( '_array_called', $array, $run ) );
        push @did, $self->_makes_elements( $array, $m, 'maybe reaching' )->@*;
        return \@did;
    }
    # _is_it($array, $node) -> is the array that a node names it? yes, no, any: it may be; or later.
    method _is_it ( $array, $node ) {
        my $base = $self->_base($node) // return 'later';
        return 'yes' if $base eq $array->{base};
        my ( $at, $of ) = ( $self->_ask( $array->{at} ), $self->_container($node) );
        return 'no'  if $at->is_none || $of->is_none;
        return 'any' if $at->leads_anywhere || $of->leads_anywhere;
        my %there = map { ( $_ => 1 ) } $at->places;
        return grep( { $there{$_} } $of->places ) ? 'any' : 'no';
    }
    # _makes_elements($array, $m, $how): an operand that is an element of it is there from then on.
    method _makes_elements ( $array, $m, $how ) {
        my @did;
        my @look = map { [ $_, $how ] } grep { blessed($_) } $m->inputs->@*;
        while (@look) {
            my ( $in, $so ) = ( shift @look )->@*;
            # (of a choice, the arm that it takes)
            if ( $in->operation eq 'TernaryExpr' ) {
                my @arm = grep { $_->operation =~ /\A(?:TernaryExpr|Subscript)\z/ } map { _untested($_) } $in->inputs->@[ 1, 2 ];
                next if !@arm;
                my $arms = $self->_arms( $in->inputs->[0] ) || return [ ['later'] ];
                my $may  = $arms == 3 ? 'maybe reaching' : $so;
                for my $k ( 1, 2 ) { push @look, [ _untested( $in->inputs->[$k] ), $may ] if $arms & $k }
                next;
            }
            next if $in->operation ne 'Subscript' || ( $in->kind // '' ) ne 'array' || $m->operation eq 'ArrayLiteral' && !$in->place;
            my $is = $self->_is_it( $array, $in->inputs->[0] );
            next if $is eq 'no';
            return [ [$is] ] if $is ne 'yes';
            my $n = $self->_key( $in, $in->inputs->[1] );
            return [ ['any'] ] if !defined $n || $n >= $POSITIONS;
            push @did, [ $so, $n ];
        }
        return \@did;
    }
    # _is_there_still($array, $element, $store) -> `$a[0] //= shift @a` names the element before the array moves, and
    # writes that one: is a store by an element that another store named already right after that one?
    method _is_there_still ( $array, $target, $store ) {
        return true if ( $targeted{ $self->_number($target) } // 0 ) < 2;
        my $m = $store->mem_in;
        while ( blessed($m) && $m->operation ne 'MemStart' && $m->operation ne 'Phi' ) {
            return true if $m->operation eq 'Assign' && grep { $_ == $target } $m->inputs->@*;
            return false if $self->_done( $array, $m )->@*;
            $m = $m->mem_in;
        }
        return true;
    }
    # _index_now($array, $n, $ref, $store) -> the index at a store of the element that was $n where the reference to it was
    # made, below 0 if it was shifted off; undef where that is not known, and `later` while there is no answer.
    method _index_now ( $array, $n, $ref, $store ) {
        my $m = $store->mem_in;
        while ( blessed($m) && $m != $ref ) {
            return if $m->operation eq 'MemStart' || $m->operation eq 'Phi';
            for my $did ( $self->_done( $array, $m )->@* ) {
                if    ( $did->[0] eq 'later' )         { return 'later' }
                elsif ( $did->[0] eq 'without_first' ) { $n-- }
                elsif ( $did->[0] !~ /\A(?:with|maybe|touched|reaching|maybe reaching|then)\z/ ) { return }
            }
            $m = $m->mem_in;
        }
        return blessed($m) ? $n : undef;
    }
    # _array_called($array, \@subs) -> not None if one of them may write an element of it, or move them.
    method _array_called ( $array, $run ) {
        my @at = $self->_ask( $array->{at} )->places;
        for my $sub ( $run->@* ) {
            return $INT if $self->_may_write( $sub, $unknown );
            for my $c (@at) { return $INT if $self->_may_write( $sub, $c ) || $self->_may_write( $sub, $c + $MOVED ) }
        }
        return $NONE;
    }
    # _tests_element($array, $pi) -> the element of it by a constant index that was tested, or undef.
    method _tests_element ( $array, $pi ) {
        my $of = $pi->inputs->[0];
        $of = $of->inputs->[0] while $of->operation eq 'Pi';
        my $named = $of;
        $of = $self->_made_to($named) // $named;
        # (or that may turn out to be one of it)
        return if $of->operation ne 'Subscript' || ( $of->kind // '' ) ne 'array' || ( $self->_base( $of->inputs->[0] ) // $array->{base} ) ne $array->{base};
        my $n = $self->_key( $of, $of->inputs->[1] );
        return if !defined $n || $n >= $POSITIONS;
        return $of if $of == $named;
        my $now = $self->_index_now( $array, $n, _untested( $named->inputs->[0] ), $pi ) // return;
        return $now eq 'later' || $now == $n ? $of : undef;
    }
    # _items_tested($array, $pi, $sub) -> its list in an arm of a test of one of its elements: there, or absent, or what is left.
    method _items_tested ( $array, $pi, $sub ) {
        my $is   = $self->_items( $array, $pi->mem_in, $sub );
        # (it was taken for one of this array before its own was known)
        my $of   = $self->_tests_element( $array, $pi ) // return $is;
        my $path = $self->_path($of) // return Chalk::IR::Analysis::Flow::List->none;
        return $is if !$is->is_known || !$self->_was_tested( $path, $pi, $self->_version( $path, $pi->mem_in, $sub )->[1] );
        return $is->tested( $path->{key}, $self->_left_by( $pi, $is->has( $path->{key} ) ), !$self->_left_by( $pi, $UNDEF )->is_none );
    }
    # _items_after($array, $m) -> its list after an operation.
    method _items_after ( $array, $m ) {
        my $done = $self->_done( $array, $m );
        # (nothing, where it was not known yet that it is done to another one)
        my $last = $done->@* ? $done->[-1][0] : '';
        return $ANY_LIST if $last eq 'any';
        return Chalk::IR::Analysis::Flow::List->none if $last eq 'later';
        return $done->[-1][1] if $last eq 'is';
        my $is = $self->_items( $array, $m->mem_in, $home[ $self->_number($m) ] );
        for my $one ( $done->@* ) {
            my ( $how, $what, $has ) = $one->@*;
            if    ( $how eq 'with' )           { $is = $is->with( $what, $has ) }
            elsif ( $how eq 'maybe' )          { $is = $is->join( $is->with( $what, $has ) ) }
            elsif ( $how eq 'touched' )        { $is = $is->touched($has) }
            elsif ( $how eq 'reaching' )       { $is = $is->reaching($what) }
            elsif ( $how eq 'maybe reaching' ) { $is = $is->join( $is->reaching($what) ) }
            elsif ( $how eq 'then' )           { $is = $is->then($what) }
            elsif ( $how eq 'after' )          { $is = $what->then($is) }
            elsif ( $how eq 'without_first' )  { $is = $is->without_first }
            else                               { $is = $is->without_last }
        }
        return $is;
    }
    # _array_change($array, $phi) -> as _change: not None if something is done to it on a way there.
    method _array_change ( $array, $phi ) {
        my $region = $phi->region;
        return $INT if $region->operation eq 'Loop' && $self->_varies( $array->{base}, $region );
        for my $m ( $self->_that_may( $OF_ARRAYS, $phi )->@* ) {
            my $i = $self->_number($m);
            if ( $m->operation eq 'Phi' ) {
                return $INT if $self->_may_change( $array, $OF_ARRAYS, $m ) && $self->_is_so( $changed{"$array->{id} $i"} //= $self->_job( '_array_change', $array, $m ) );
                next;
            }
            $self->_ask($i) if !$reached[$i];
            return $INT if $reached[$i] && $self->_done( $array, $m )->@*;
        }
        return $NONE;
    }
    # _items_meet($array, $phi) -> its list where ways meet that change it. One that a loop makes anew has its first there.
    method _items_meet ( $array, $phi ) {
        my $region = $phi->region;
        my $sub    = $home[ $self->_number($phi) ];
        return $self->_items_at_first( $array, $sub ) if $region->operation eq 'Loop' && $self->_varies( $array->{base}, $region );
        my $is   = Chalk::IR::Analysis::Flow::List->none;
        my @ways = $region->inputs->@*;
        for my $k ( 0 .. $phi->inputs->$#* ) {
            my $way = $ways[$k];
            $self->_ask( $self->_number($way) ) if blessed($way);
            $is = $is->join( $self->_items( $array, $phi->inputs->[$k], $sub ) ) if !blessed($way) || $self->_goes_on($way);
        }
        return $is;
    }

    # _version($path, $memory, $sub) -> [ what the path has there, its source ]
    method _version ( $path, $m, $sub ) {
        my $at_no_memory = !blessed($m);
        my $is = $NONE;
        my $by = $self->_written_as($path);
        my $from;
        my %came;    # number of a merge -> the way that control took there
        while ( blessed( $m = $self->_last_that( $by, $m ) ) && $m->operation ne 'MemStart' ) {
            if ( $m->operation eq 'Phi' ) {
                my $i = $self->_number($m);
                my $way = $came{ $self->_number( $m->region ) };
                if ( defined $way ) { $m = $m->inputs->[$way]; next }
                if ( !$self->_may_change( $path, $by, $m ) || !$self->_is_so( $changed{"$path->{id} $i"} //= $self->_job( '_change', $path, $m ) ) ) {
                    $m = $self->_above($m);
                    next;
                }
                my $has = $self->_ask( $version{"$path->{id} $i"} //= $self->_job( '_meet', $path, $m ) );
                return [ $is->join($has), $from // "p$i $path->{id}" ];
            }
            # (what was tested is what the path has: the value, and so what the test left of it)
            if ( $m->operation eq 'Pi' ) {
                if ( _says_the_way($m) ) {
                    $came{ $self->_number( _itself($m)->region ) } //= $m->way;
                    $m = $m->mem_in;
                    next;
                }
                if ( $m->test eq 'given' ) {
                    my $group = $self->_path( _itself($m) );
                    return [ $is->join( $self->_given_by_match($m) ), $from // $self->_version( $path, $m->mem_in, $sub )->[1] ] if $group && $group == $path;
                    $m = $m->mem_in;
                    next;
                }
                if ( !$self->_may_be_tested( $path, $m ) ) { $m = $m->mem_in; next }
                my ( $has, $its ) = $self->_version( $path, $m->mem_in, $sub )->@*;
                $has = $self->_left_by( $m, $has ) if $self->_was_tested( $path, $m, $its );
                return [ $is->join($has), $from // $its ];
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
        return [ $is->join( $self->_whole( $path, false, $sub, $at_no_memory ) ), $from // "s$sub $path->{id}" ];
    }

    # _was_tested($path, $pi, $source) -> is the value that a path has at a Pi the one that was tested?
    # WHILE THE LOOP RUNS the two sources may differ for a moment only, and a type that was given is never taken back.
    # So they are one until nothing else changes any more; those that differ then are two from there on, all at once.
    method _was_tested ( $path, $pi, $source ) {
        $source //= '';
        my $i = $self->_number($pi);
        my $name = "$path->{id} $i";
        return false if $self->_is_so( $apart{$name} //= $self->_new_item );
        if ( $source eq ( $self->_source( $pi->inputs->[0] ) // '' ) ) { delete $doubts{$name} }
        else                                                          { $doubts{$name} = $apart{$name} }
        return true;
    }
    # _may_be_tested($path, $pi) -> could it be, by how it is written? That is known from the start.
    method _may_be_tested ( $path, $pi ) {
        return !!grep { _are_alike( $path->{shape}, $_ ) } ( $tested[ $self->_number($pi) ] //= $self->_shapes_of($pi) )->@*;
    }
    # _shapes_of($pi) -> [ how each variable, element or field is written that has the value tested ].
    method _shapes_of ($pi) {
        my $of = _itself($pi);
        my @node = $of->operation eq 'Assign' ? $of->inputs->[0] : $of;
        for my $by ( grep { blessed($_) } $of->consumers->@* ) {
            my $op = $by->operation;
            if    ( $op eq 'Assign' && !defined $by->targets || $op eq 'EntryWrite' || $op eq 'CellWrite' ) { push @node, $by->inputs->[0] }
            elsif ( $op eq 'FieldInit' || $op eq 'MakeCell' )                      { push @node, $by }
        }
        # (code that nothing reaches may store it too)
        return [ map { $self->_shape($_) } grep { exists $number{ refaddr($_) } } @node ];
    }
    # _shape($node) -> which variable it is, or what kind of place it names, with the key of an element that is a constant.
    method _shape ($node) {
        my $op = $node->operation;
        return '[' . ( $node->inputs->[1]->operation eq 'Constant' ? $node->inputs->[1]->value // '' : '' ) if $op eq 'Subscript';
        return 'g' . $self->_variable($node) if $op eq 'RegexCapture';
        return 'v' if $op =~ /\A(?:MakeCell|CellRead|CellParam)\z/;
        return $op eq 'PostfixDeref' ? '$' : $op =~ /\A(?:LexicalAccess|EntryDef|FieldAccess|FieldInit)\z/ ? 'v' . $self->_variable($node) : '';
    }
    # _are_alike($shape, $other) -> may they be one? (An element by a key that is no constant may be any, and so may the
    # variable of a closure.)
    sub _are_alike ( $x, $y ) {
        return true if $x eq $y;
        return length $x && length $y && substr( $x, 0, 1 ) eq substr( $y, 0, 1 ) && ( length $x == 1 || length $y == 1 );
    }

    # _whole($path, $moved) -> what any write gives the places it may be. An element may be absent, but for
    # one that a loop over all of them is at, while none moves.
    method _whole ( $path, $moved = false, $sub = undef, $at_no_memory = false ) {
        # (`$_` stands for the elements of every list of the program: one item has them for all its reads)
        return $self->_ask( $path->{whole} //= $self->_job( '_of_every_write', $path ) ) if !defined $path->{base};
        my $at = $self->_ask( $path->{at} );
        return $SCALAR if $at->leads_anywhere;
        my $is = $NONE;
        for my $p ( $at->places ) {
            $is = $is->join( $self->_has($p) );
            next if !defined $path->{base} || !defined $in[$p] || !$moved && $path->{counted};
            # (an argument is there from the start, if every call gives one)
            next if !$moved && $list[ $in[$p] ] && defined $key[$p] && !$self->_may_lack( $in[$p], $key[$p] );
            next if defined $sub && $self->_is_made_with( $path, $p, $sub, $at_no_memory );
            $is = $is->join($UNDEF);
        }
        return $is;
    }
    # _of_every_write($path) -> what any write gives a variable, or what a reference leads to.
    method _of_every_write ($path) {
        my $at = $self->_ask( $path->{at} );
        return $SCALAR if $at->leads_anywhere;
        my $is = $NONE;
        $is = $is->join( $self->_has($_) ) for $at->places;
        return $is;
    }
    # _of_other_writes($path) -> what others than the sub that declares it give it: a call may.
    method _of_other_writes ($path) {
        my $is = $NONE;
        $is = $is->join( $self->_has( $_, defined $in[$_] ? 0 : $OTHERS ) ) for $self->_ask( $path->{at} )->places;
        return $is;
    }
    # _of_any_time($path) -> what code that may run at any time gives it, and perl itself.
    method _of_any_time ($path) {
        my $at = $self->_ask( $path->{at} );
        my $is = $NONE;
        my @at = $at->places;
        @at = ($unknown) if $at->leads_anywhere;
        for my $p (@at) {
            $is = $is->join( $self->_any_time($p) );
            $is = $is->join( $self->_ask($p) ) if $own[ $in[$p] // $p ];
        }
        return $is;
    }
    # _is_made_with($path, $place, $sub, $at_no_memory) -> is it an element that `{...}`, or the list of a `my`, gives the
    # hash that is made there? Nothing has been done to that on the way. (Where an array has lost an element only its list
    # says so: for one that is not asked at no memory.)
    method _is_made_with ( $path, $p, $sub, $at_no_memory ) {
        my ($i) = $path->{base} =~ /\An([0-9]+)\z/ or return false;
        my $c    = $in[$p];
        my $made = $nodes[$i];
        return false if $home[$i] ne $sub || !defined $path->{key} || $self->_variable($made) != $c;
        return false if $self->_is_so( $unknown + $ALWAYS ) || $ties && $self->_is_so( $unknown + $TIED ) || $own[$c];
        for my $why ( $ALWAYS, $STANDS, $TIED ) { return false if $self->_is_so( $c + $why ) }
        return !$self->_lacks( $c, $path->{key} ) if $made->operation eq 'HashLiteral';
        return false if $made->operation ne 'ArrayLiteral' || !$at_no_memory || $path->{key} >= $POSITIONS;
        my $has = $self->_items_made($made);
        return $has->is_none || $has->is_known && !$has->may_lack( $path->{key} );
    }

    # _change($path, $phi) -> not None if an operation may write the path on a way to where ways meet, from the
    # memory above it, that all of them come from. If none does, the path has there what it has above.
    # At the top of a loop a part that the loop makes anew was another one on the turn before.
    method _change ( $path, $phi ) {
        my $region = $phi->region;
        return $INT if $region->operation eq 'Loop' && grep { $self->_varies( $_, $region ) } $path->{parts}->@*;
        return $INT if $self->_within($phi)->{$WAY};
        my $by = $self->_written_as($path);
        for my $m ( $self->_that_may( $by, $phi )->@* ) {
            if ( $m->operation eq 'Phi' ) {
                return $INT if $self->_may_change( $path, $by, $m ) && $self->_is_so( $changed{ "$path->{id} " . $self->_number($m) } //= $self->_job( '_change', $path, $m ) );
                next;
            }
            my $i = $self->_number($m);
            $self->_ask($i) if !$reached[$i];
            return $INT if $reached[$i] && $self->_effect( $path, $m )->[0];
        }
        return $NONE;
    }
    # WRITES BY PLACE. What an operation may write is known from how its targets are written, before any type is: a
    # variable by its name ("v" and its place), one that a closure names ($CELL), or anything that has no name of its
    # own ($NAMELESS: an element, what a reference leads to, what a sub does). A search looks only at those that may
    # write what it is for.

    # _made_to($node) -> the place in `${ \... }`, or undef. What a foreach is at is written `${ T ? \$a[$i] : undef }`, where T
    # is known to hold: it is the element, for the loop is at $i still.
    method _made_to ($node) {
        return if $node->operation ne 'PostfixDeref' || $node->sigil ne '$';
        my $by = _untested( $node->inputs->[0] );
        if ( $by->operation eq 'TernaryExpr' && $node->inputs->[0]->operation eq 'Pi' && $by->inputs->[1]->operation eq 'Ref' && $by->inputs->[2]->operation eq 'Constant' ) {
            $by = $by->inputs->[1];
            my $at = $by->inputs->[0];
            return if $at->operation ne 'Subscript' || !$counted{ join ' ', map { $self->_number($_) } $at->inputs->@* };
        }
        return if $by->operation ne 'Ref' || !$self->_is_place( $by->inputs->[0] );
        return $by->inputs->[0];
    }

    # _files($m) -> [ what it may write, in those words ]; none for one that only reads.
    method _files ($m) {
        my $op = $m->operation;
        if ( $op eq 'Pi' ) {
            return [ $EVERY, $WAY ] if _says_the_way($m);
            # (what a match gave is a variable's by its name, or a group's)
            my $shapes = $m->test eq 'given' ? [ $self->_shape( _itself($m) ) ] : ( $tested[ $self->_number($m) ] //= $self->_shapes_of($m) );
            my %as     = ( $EVERY => true );
            for my $shape ( $shapes->@* ) {
                $as{ $shape =~ /\Av[0-9]/ ? $shape : $NAMELESS } = true;
                $as{$CELL} = true if $shape eq 'v';
            }
            return [ sort keys %as ];
        }
        if ( $op eq 'Ref' || $op eq 'ArrayLiteral' ) { return $self->_blocks($m)->@* ? [ $EVERY, $NAMELESS ] : [ $EVERY, $MAKES ] }
        return $self->_blocks($m)->@* ? [ $EVERY, $NAMELESS ] : [] if !$WRITES{$op} || $op eq 'LocalAlias';
        # (a builtin may fill what it is handed)
        my @to;
        if    ( $op eq 'Call' )                          { @to = grep { $self->_is_place($_) } $m->inputs->@* }
        elsif ( $op eq 'FieldInit' || $op eq 'MakeCell' ) { @to = ($m) }
        elsif ( $op eq 'Assign' )                        { @to = $m->inputs->@[ 0 .. ( $m->targets // 1 ) - 1 ] }
        else                                             { @to = ( $m->inputs->[0] ) }
        my %as = ( $EVERY => true );
        $as{$NAMELESS} = true if $op eq 'Call' || $op eq 'Delete' || $op eq 'ElemRestore' || $self->_blocks($m)->@*;
        for my $target (@to) {
            my $to = $target;
            # (as _path has it: what is written there is the variable's for sure, and a search that went by it would give
            # what the variable had before)
            while ( my $made = $self->_made_to($to) ) { $to = $made }
            my $kind  = $to->operation;
            my $named = $kind =~ /\A(?:LexicalAccess|EntryDef|FieldAccess|FieldInit|MakeCell)\z/ && ( $to == $m || $self->_is_place($to) ) && !( $kind eq 'MakeCell' && $to->of_element );
            my $p = $named ? $self->_variable($to) : undef;
            $as{"v$p"}     = true if defined $p;
            $as{$CELL}     = true if $kind =~ /\A(?:MakeCell|CellParam|CellRead)\z/;
            $as{$NAMELESS} = true if !defined $p || $to != $target || $renamed{$p} || $kind eq 'MakeCell';
        }
        return [ sort keys %as ];
    }
    # _written_as($path) -> [ the words for what may write it, or be a test of it ].
    method _written_as ($path) {
        # (once it may be several, or anything, it stays so: what else it may be is nothing to ask for)
        return $BY_ANY if $path->{by_any};
        my $at = $self->_ask( $path->{at} );
        my @at = $at->places;
        if ( $at->leads_anywhere || substr( $path->{shape}, 0, 1 ) ne '[' && @at > 1 ) {
            $path->{by_any} = true;
            return $BY_ANY;
        }
        return $BY_NO_NAME if substr( $path->{shape}, 0, 1 ) eq '[' && !grep { !defined $in[$_] } @at;
        return $BY_ANY     if @at != 1 || $path->{shape} ne "v$at[0]" || defined $in[ $at[0] ];
        # (what only the sub that declares it writes, by its name)
        my $by = $self->_has( $at[0], $OTHERS )->is_none ? $CELL : $NAMELESS;
        return $path->{by}{$by} //= [ $path->{shape}, $by ];
    }
    # _says_the_way($m) -> is it a Pi that says which way control came to a merge? All that is read there is as it was on
    # that way, so every search stops at it.
    sub _says_the_way ($m) { return $m->operation eq 'Pi' && $m->test eq 'came by' }
    # _last_that(\@words, $m) -> $m, or the last memory above it that may write one of these; or one where ways meet, or the start.
    method _last_that ( $by, $m ) {
        while ( blessed($m) ) {
            my $op = $m->operation;
            return $m if $op eq 'Phi' || $op eq 'MemStart' || _says_the_way($m);
            my $i     = $self->_number($m);
            my $run   = $run_of[$i] // $self->_find_run($m);
            my $here  = $nth_of[$i];
            my $first = -1;
            for my $word ( $by->@* ) {
                my $of = $run->{by}{$word} // next;
                # (the last of these numbers that is not after $here)
                my ( $low, $high ) = ( 0, scalar $of->@* );
                while ( $low < $high ) {
                    my $mid = ( $low + $high ) >> 1;
                    if   ( $of->[$mid] <= $here ) { $low = $mid + 1 }
                    else                          { $high = $mid }
                }
                $first = $of->[ $low - 1 ] if $low && $of->[ $low - 1 ] > $first;
            }
            return $run->{of}[$first] if $first >= 0;
            $m = $run->{above};
        }
        return $m;
    }
    # _find_run($m) -> { of: the operations that follow one another, by: { word => which of them }, above }.
    method _find_run ($m) {
        my @look;
        my $at = $m;
        while ( blessed($at) && $at->operation ne 'Phi' && $at->operation ne 'MemStart' && !_says_the_way($at) && !$run_of[ $self->_number($at) ] ) {
            push @look, $at;
            $at = $at->mem_in;
        }
        my $run = blessed($at) ? $run_of[ $self->_number($at) ] : undef;
        # (of two ways that part there, one goes on with its run)
        $run = undef if $run && $run->{of}[-1] != $at;
        $run //= { of => [], by => {}, above => $at };
        for my $one ( reverse @look ) {
            my $i = $self->_number($one);
            my $n = $run->{of}->@*;
            push $run->{of}->@*, $one;
            $run_of[$i] = $run;
            $nth_of[$i] = $n;
            for my $word ( $self->_files($one)->@* ) { push $run->{by}{$word}->@*, $n }
        }
        return $run;
    }

    # _between($phi) -> { word => [ the memory operations on the ways to it from above that may write that ] }; `ways`
    # for an inner meeting, that one for them all.
    method _between ($phi) {
        return $between{ $self->_number($phi) } //= do {
            my %seen = map { ( $self->_number($_) => true ) } $phi, $self->_above($phi) // ();
            my %by   = ( ways => [] );
            my @look = $phi->inputs->@*;
            while (@look) {
                my $m = pop @look;
                next if !blessed($m) || $m->operation eq 'MemStart' || $seen{ $self->_number($m) }++;
                if ( $m->operation eq 'Phi' ) {
                    push $by{ways}->@*, $m;
                    push @look, $self->_above($m);
                    next;
                }
                for my $word ( $self->_files($m)->@* ) { push $by{$word}->@*, $m }
                push @look, $m->mem_in;
            }
            \%by;
        };
    }
    # _that_may(\@words, $phi) -> [ those that may write one of these, and the inner meetings ].
    method _that_may ( $by, $phi ) {
        my $of = $self->_between($phi);
        my @all;
        for my $word ( $by->@*, 'ways' ) {
            my $some = $of->{$word} // next;
            push @all, $some->@*;
        }
        return \@all;
    }
    # _may_change($path, \@words, $phi) -> may an operation on the ways to it write it, by how that is written? Or is a
    # part of it made anew by the loop?
    method _may_change ( $path, $by, $phi ) {
        my $in = $self->_within($phi);
        # (where an arm knows which way it came, the path may have less there than above, whatever writes it)
        return true if $in->{$WAY};
        for my $word ( $by->@* ) { return true if $in->{$word} }
        my $region = $phi->region;
        return false if $region->operation ne 'Loop';
        for my $part ( $path->{parts}->@* ) { return true if $self->_varies( $part, $region ) }
        return false;
    }
    # _within($phi) -> { each word for what is written on the ways to it }, with the ways to the meetings on them.
    method _within ($phi) {
        my @look = ($phi);
        while (@look) {
            my $at = $look[-1];
            my $i  = $self->_number($at);
            if ( $within{$i} ) { pop @look; next }
            my $of    = $self->_between($at);
            my @first = grep { !$within{ $self->_number($_) } } $of->{ways}->@*;
            if (@first) { push @look, @first; next }
            my %in = map { ( $_ => true ) } grep { $_ ne 'ways' } keys $of->%*;
            for my $inner ( $of->{ways}->@* ) {
                for my $word ( keys $within{ $self->_number($inner) }->%* ) { $in{$word} = true }
            }
            $within{$i} = \%in;
        }
        return $within{ $self->_number($phi) };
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
            return $self->_whole( $path, false, $sub );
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
            next if defined $path->{base} && defined $by->{base} && $self->_are_two( $path->{base}, $by->{base} ) || !$self->_may_be_one( $path, $by );
            # (what may be anywhere is not where an array of its own is kept)
            next if $has->may_be('container') && $self->_ask( $path->{at} )->leads_anywhere;
            $is  = $is->join($has);
            $may = $MAY;
        }
        my ( $moved, $grows ) = $self->_moved($m);
        return [ $GONE, $is ] if $moved && ( !$grows || $path->{from_end} ) && !( $path->{arg} && $self->_shifts_args($m) ) && $self->_is_in( $path, $moved );
        if ( ( $op eq 'Call' || $self->_blocks($m)->@* ) && $self->_ran($m)->@* ) {
            my $many = $path->{by_any} && !defined $path->{base};
            my @at   = $many ? () : $self->_ask( $path->{at} )->places;
            # (what only the sub that declares it writes, by its name, no call writes)
            return [ $may, $is ] if @at && !grep { defined $in[$_] || !$self->_has( $_, $OTHERS )->is_none } @at;
            # (a call by a name may run the same subs wherever it is)
            my $run  = $self->_ran($m);
            my $does = $self->_ask( $called{ join "\n", $path->{id}, $run->@* } //= $self->_job( '_called', $path, $run ) );
            return [ $GONE, $is ] if $does == $STR;
            if ( !$does->is_none ) {
                $is  = $is->join( $self->_ask( $path->{others} //= $self->_job( '_of_other_writes', $path ) ) ) if $many;
                $is  = $is->join( $self->_has( $_, defined $in[$_] ? 0 : $OTHERS ) ) for @at;
                $may = $MAY;
            }
        }
        return [ $may, $is ];
    }

    # _called($path, \@subs) -> Int if one of them may write the path, Str if one may write anything or move elements.
    method _called ( $path, $run ) {
        my $at = $self->_ask( $path->{at} );
        return $NONE if $at->is_none;
        return $STR  if $at->leads_anywhere;
        my $does = $NONE;
        my @at   = $at->places;
        for my $sub ( $run->@* ) {
            return $STR if $self->_may_write( $sub, $unknown );
            for my $p (@at) {
                my $c    = $in[$p];
                my $what = $some[$p] ? $c : $p;
                return $STR if defined $c && $self->_may_write( $sub, $c + $MOVED );
                $does = $INT if $self->_may_write( $sub, $what ) || defined $c && !$some[$p] && grep { $self->_may_write( $sub, $_ ) } $self->_rests_of($p);
            }
        }
        return $does;
    }

    # _may_be_one($path, $other) -> may two paths, that are not one, name one place?
    method _may_be_one ( $x, $y ) {
        # (that stays so: of those with many places one item says it for all who ask)
        return $self->_are_one( $x, $y ) if !( $x->{by_any} || $y->{by_any} );
        return $self->_is_so( $one{"$x->{id} $y->{id}"} //= $self->_job( '_one_of_many', $x, $y ) );
    }
    method _one_of_many ( $x, $y ) { return $self->_are_one( $x, $y ) ? $INT : $NONE }
    method _are_one ( $x, $y ) {
        # (two elements of a list of arguments may be one variable)
        return false if defined $x->{key} && defined $y->{key} && $x->{base} eq $y->{base} && $x->{key} ne $y->{key} && !$self->_ask( $x->{at} )->leads_anywhere
            && !grep { defined $in[$_] && $list[ $in[$_] ] } $self->_ask( $x->{at} )->places;
        my ( $at, $by ) = map { $self->_ask( $_->{at} ) } $x, $y;
        return false if $at->is_none || $by->is_none;
        return true if $at->leads_anywhere || $by->leads_anywhere;
        my %there = map { ( $_ => 1 ) } $by->places;
        for my $p ( $at->places ) {
            return true if $there{$p};
            my $c = $in[$p] // next;
            if ( $some[$p] ) { return true if grep { defined $in[$_] && $in[$_] == $c && ( $some[$_] || !$from[$p] || $key[$_] >= $from[$p] ) } $by->places }
            else { return true if grep { $there{$_} } $self->_rests_of($p) }
        }
        return false;
    }
    # _is_in($path, $containers) -> may the path be an element of one of them?
    # _are_two($base, $other) -> are they two arrays or hashes, each known by its own literal? (B::SoN writes one that
    # no reference leads to, where it is filled anew, as another literal: it has the places of the first.)
    method _are_two ( $base, $other ) {
        return false if $base eq $other;
        for my $of ( $base, $other ) {
            my ($i) = $of =~ /\An([0-9]+)\z/ or return false;
            return false if $nodes[$i]->operation !~ /\A(?:Array|Hash)Literal\z/ || $self->_hands_on( $nodes[$i] );
        }
        return true;
    }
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
                # (a scalar takes one value of what gives a list)
                my $is = $self->_ask_node( $in[1] );
                return [ $in[0], $is->may_be('several') ? $SCALAR : $is, $in[1] ];
            }
            my @value = splice @in, $m->targets;
            my ( @each, $taken );
            for my $k ( 0 .. $#in ) {
                # (an array or a hash takes the rest: what is after it gets nothing)
                if ( $self->_is_whole_target( $in[$k] ) ) { $taken = true; next }
                if ($taken) {
                    push @each, [ $in[$k], $UNDEF ] if $self->_is_place( $in[$k] );
                    next;
                }
                if ( $in[$k]->operation eq 'Slice' ) { push @each, [ $in[$k], $self->_one_of( \@value ), undef, true ] }
                elsif ( $self->_is_place( $in[$k] ) ) {
                    my $slot = $self->_slot( \@in, $k );
                    push @each, defined $slot ? [ $in[$k], $self->_nth( \@value, $slot, $m )->@* ] : [ $in[$k], $self->_one_of( \@value ) ];
                }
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
        # (a method of a file handle may fill what it is given, as read does)
        if ( my $does = $op eq 'Call' && $self->_of_a_handle($m) ) {
            my $fills = $does->{fills} && $m->inputs->[ $does->{fills} ];
            return $fills && $self->_is_place($fills) ? [ $fills, $does->{as} && !$ties ? $STR : $SCALAR, undef, true ] : ();
        }
        # (utf8::encode and its kin leave text, or the undef there was)
        if ( $op eq 'Call' && $m->xs && $m->name =~ /\Autf8::/ ) {
            my $target = $m->inputs->[0];
            return $target && $self->_is_place($target) ? [ $target, $STR, undef, true ] : ();
        }
        if ( $op eq 'FieldInit' ) { return [ $m, $self->_ask_node( $m->inputs->[1] ), $m->inputs->[1] ] }
        if ( $op eq 'MakeCell' ) {
            # (T1 has an undef for `$self`, which is what the method is called on)
            return () if $m->cell_name eq '$self' && $takes_self{ $home[ $self->_number($m) ] };
            return () if $m->of_element || $located{ $home[ $self->_number($m) ] . ' ' . $m->cell_name };
            return [ $m, $self->_ask_node( $m->inputs->[0] ), $m->inputs->[0] ];
        }
        if ( ( $op eq 'RegexSubst' || $op eq 'Transliterate' ) && $m->is_in_place || $op eq 'Call' && $m->writes_first_argument ) {
            my $target = $m->inputs->[0];
            return $self->_is_place($target) ? [ $target, $STR, undef, true ] : ();
        }
        return $op eq 'Call' && $m->is_builtin ? $self->_filled($m) : ();
    }
    # _declarations($call) -> what CORE.tpm declares for the builtin it calls, which B::SoN may give perl's name of its op.
    method _declarations ($call) {
        return Chalk::Grammar::Perl::CoreTable::declared( Chalk::Grammar::Perl::BuiltinTable::fact( $call->name, 'declared_as' ) // $call->name );
    }
    # _filled($call) -> the same for the operands that CORE.tpm says a builtin fills: one for a handle has a new one
    # where it was undef, any other has text.
    method _filled ($call) {
        my @in = $call->inputs->@*;
        my $declared = $self->_declarations($call) // return ();
        my @filled;
        for my $one ( $declared->@* ) {
            my $writes = $one->{attributes}{writes} // next;
            my %fills  = map { ( $_ => true ) } split /, /, $writes;
            my $params = $one->{params} // next;
            my @takes  = $params->@*;
            next if @in > @takes && !grep { $_ eq 'List' } $takes[-1]{type}->@*;
            for my $k ( grep { $_ < @in && $fills{ $takes[$_]{name} =~ s/\A\W+//r } } 0 .. $#takes ) {
                my $handle = grep { $_ eq 'Glob' || $_ eq 'FileHandle' } $takes[$k]{type}->@*;
                push @filled, [ $in[$k], $handle ? $HANDLE : $ties ? $SCALAR : $STR, undef, true ] if $self->_is_place( $in[$k] );
            }
        }
        return @filled;
    }
    method _is_place ($node) {
        my $op = $node->operation;
        return !$self->_is_whole_field($node) if $op eq 'FieldAccess';
        return $op eq 'PostfixDeref' || $op eq 'LexicalAccess' || $op eq 'EntryDef' ? $node->sigil eq '$' : $PLACE{$op} // false;
    }

    # _is_whole_field($node) -> is the field an array or a hash? (Its class says so, the node does not.)
    method _is_whole_field ($node) { return $node->operation eq 'FieldAccess' && $whole_field{ $node->field_stash . ' ' . $node->field_index } // false }

    # _slot(\@targets, $k) -> how many values of a list the targets before that one take: a slice as many as it has
    # keys, and undef where a key is a list itself.
    method _slot ( $to, $k ) {
        my $slot = 0;
        for my $j ( 0 .. $k - 1 ) {
            my $target = $to->[$j];
            if ( $target->operation ne 'Slice' ) { $slot++; next }
            my @keys = $target->inputs->@*;
            pop @keys;
            return if grep { $self->_is_aggregate($_) || $self->_is_list($_) } @keys;
            $slot += @keys;
        }
        return $slot;
    }

    # _one_of(\@values) -> what one of them may be, or undef past their end.
    method _one_of ($values) {
        my $is = $UNDEF;
        $is = $is->join( $self->_each($_) ) for $values->@*;
        return $is;
    }
    method _is_whole_target ($node) {
        my $op = $node->operation;
        # (an array is its literal where B::SoN knows which one it is)
        return true if $op eq 'ArrayLiteral' || $op eq 'HashLiteral' || $op eq 'ArgsSource';
        return $self->_is_whole_field($node) if $op eq 'FieldAccess';
        return ( $op eq 'PostfixDeref' || $op eq 'LexicalAccess' || $op eq 'EntryDef' ) && ( $node->sigil eq '@' || $node->sigil eq '%' );
    }

    # WHAT IS WHERE IN A LIST: _laid(\@operands, $node) -> { least: how many values it has at least, parts }, or
    # undef while an operand has none. A part is { node, is, many: an array, a hash or a list; at: the index its
    # first value has at least; exact: it has that one; gone: how many arguments were shifted off @_, undef: any }.
    method _laid ( $operands, $of ) {
        my ( $least, $exact, @parts ) = ( 0, true );
        for my $node ( map { $self->_spread($_)->@* } $operands->@* ) {
            my $is = $self->_ask_node($node);
            return if $is->is_none;
            my $many = $is->may_be( 'several', 'container' );
            my $gone = $many && $node->operation eq 'ArgsSource' ? $self->_gone_at($of) : 0;
            my $list = $many ? $self->_list_of( $node, $of ) // $self->_list_given( $node, $of ) : undef;
            return if $list && $list->is_none;
            push @parts, { node => $node, is => $is, many => $many, at => $least, exact => $exact, gone => $gone, list => $list };
            if ($list) {
                $least += $list->sure;
                $exact = false if !$list->is_exact;
            }
            elsif ($many) {
                my $has = $self->_fewest($is) - ( $gone // $POSITIONS );
                $least += $has if $has > 0;
                $exact = false;
            }
            else { $least++ }
        }
        return { least => $least, parts => \@parts };
    }
    # _list_given($node, $of) -> the list that an operation on lists gives there, by its positions: one put in another
    # order, repeated, or picked from by numbers that the program names. undef where it is not one of these.
    method _list_given ( $node, $of ) {
        return if $ties || $uncertain && $uncertain == $node;
        my $op = $node->operation;
        return $self->_list_if_matched($node)->join( Chalk::IR::Analysis::Flow::List->of( 0, [], $NONE ) ) if $op eq 'RegexMatch' || $op eq 'Match';
        return Chalk::IR::Analysis::Flow::List->of( 0, [], $STR ) if $op eq 'BacktickExpr';
        if ( $op eq 'TernaryExpr' ) {
            my $arms = $self->_arms( $node->inputs->[0] );
            my $list = Chalk::IR::Analysis::Flow::List->none;
            for my $k ( 1, 2 ) {
                my $one = $self->_list_given( $node->inputs->[$k], $of ) // return;
                $list = $list->join($one) if $arms & $k;
            }
            return $list;
        }
        my $sorts = $op eq 'Call' && $node->is_builtin && Chalk::Grammar::Perl::BuiltinTable::fact( $node->name, 'reorders' );
        return if !$sorts && $op ne 'Repeat' && $op ne 'Slice';
        # (a slice of an array names it last; of a list, the numbers are counted)
        my $of_array = $op eq 'Slice' && ( $node->kind // '' ) eq 'array';
        return if $op eq 'Slice' && !$of_array && !defined $node->index_count;
        my $from = $op eq 'Repeat' ? $self->_repeated($node) : $node->inputs;
        my @in   = $from->@*;
        return if !@in;
        my @by;
        if    ( $op eq 'Repeat' ) { push @by, $node->inputs->[1] }
        elsif ( $op eq 'Slice' )  { @by = splice @in, 0, $of_array ? $#in : $node->index_count }
        return if grep { $_->operation ne 'Constant' || $uncertain && $uncertain == $_ || ( $_->value // '' ) !~ /\A[0-9]{1,2}\z/ } @by;
        # (`$r->@[0, 1]` names the reference)
        my $by_ref = $of_array && !$self->_is_aggregate( $in[0] );
        return if $by_ref && !blessed( $node->mem_in );
        my $list = $by_ref ? $self->_items_led_to( $in[0], $node ) : $self->_listed( \@in, $node );
        # (its elements were picked at the one, and are read at the other)
        if ( blessed( $of->mem_in ) && blessed( $node->mem_in ) && $of->mem_in != $node->mem_in && $list->is_known ) {
            return if ( $by_ref ? $self->_items_led_to( $in[0], $of ) : $self->_listed( \@in, $of ) ) != $list;
        }
        return $list->is_none ? $list : undef if !$list->is_known;
        my $none = Chalk::IR::Analysis::Flow::List->of( 0, [], $NONE );
        if ($sorts) {
            my $each  = $list->each;
            my @there = map { $each } 1 .. $list->sure;
            return Chalk::IR::Analysis::Flow::List->of( $list->sure, \@there, $list->is_exact ? $NONE : $each );
        }
        if ( $op eq 'Repeat' ) {
            return if $by[0]->value > $POSITIONS;
            my $all = $none;
            $all = $all->then($list) for 1 .. $by[0]->value;
            return $all;
        }
        # (picking from an empty list gives none; an array has its places)
        my @one    = map { $list->value( $_->value ) } @by;
        my $picked = Chalk::IR::Analysis::Flow::List->of( scalar(@by), \@one, $NONE );
        return $picked if $list->sure || $of_array;
        return $list->is_exact ? $none : $picked->join($none);
    }

    # _items_led_to($reference, $at) -> the list of the array that it leads to, at the memory that $at reads.
    method _items_led_to ( $ref, $at ) {
        my $array = $self->_array($ref) // return Chalk::IR::Analysis::Flow::List->none;
        return $self->_items( $array, $at->mem_in, $home[ $self->_number($at) ] );
    }

    # _spread($node) -> [ the values that an operand of a list stands for ]: itself, but for one that repeats a list,
    # or picks from it, by a number that the program names.
    method _spread ($node) {
        my $op = $node->operation;
        return [$node] if $op ne 'Repeat' && $op ne 'Slice' || $uncertain && $uncertain == $node;
        return [$node] if $op eq 'Slice' && !defined $node->index_count;
        my @by = ( $node->inputs->[1] );
        @by = $node->inputs->@[ 0 .. $node->index_count - 1 ] if $op eq 'Slice';
        return [$node] if grep { $_->operation ne 'Constant' || $uncertain && $uncertain == $_ || ( $_->value // '' ) !~ /\A[0-9]{1,2}\z/ } @by;
        my @of = $self->_repeated($node)->@*;
        @of = $node->inputs->@[ @by .. $node->inputs->$#* ] if $op eq 'Slice';
        return [$node] if !@of || grep { $_ == $node || $self->_ask_node($_)->may_be( 'several', 'container' ) } @of;
        if ( $op eq 'Repeat' ) { return @of * $by[0]->value > 64 ? [$node] : [ map { @of } 1 .. $by[0]->value ] }
        return [$node] if grep { $_->value > $#of } @by;
        return [ map { $of[ $_->value ] } @by ];
    }
    # _repeated($node) -> [ the operands ] of the list that an `x` repeats; none, where it repeats a string.
    method _repeated ($node) {
        my $list = $node->inputs->[0];
        $list = $list->inputs->[0] while $list->operation eq 'Coerce';
        return [] if $list->operation ne 'ArrayLiteral' || defined $list->symbol;
        return $list->inputs;
    }
    # _fewest($type) -> how many values a list of that type has at least.
    method _fewest ($is) {
        return 0 if $is->may_be('several') || $is->leads_anywhere;
        my $least = $is->single->is_none ? $POSITIONS + 1 : 1;
        for my $c ( $is->places ) {
            return 0 if !$list[$c];
            $self->_ask($c);
            $least = $least[$c] if defined $least[$c] && $least[$c] < $least;
        }
        return $least;
    }
    # _shorter($list, $n): it may have only that many.
    method _shorter ( $c, $n ) {
        return if defined $least[$c] && $least[$c] <= $n;
        $least[$c] = $n;
        $self->_wake($c);
        return;
    }

    # _nth(\@operands, $k, $node) -> [ what the value at a position of a list is, its node if it is one ].
    method _nth ( $operands, $k, $of ) {
        my $laid = $self->_laid( $operands, $of ) // return [$NONE];
        my $all  = $NONE;
        for my $part ( $laid->{parts}->@* ) {
            last if $part->{at} > $k;
            my $exact = $part->{exact};
            if    ( !$part->{many} && !$exact )             { $all = $all->join( $part->{is} ) }
            elsif ( !$part->{many} )                        { return [ $part->{is}, $part->{node} ] if $part->{at} == $k }
            elsif ( $part->{list} && !$exact )              { $all = $all->join( $part->{list}->each ) }
            elsif ( $part->{list} ) {
                my $n = $k - $part->{at};
                return [ $part->{list}->at->[$n] ] if $n < $part->{list}->sure;
                $all = $all->join( $part->{list}->has($n) );
            }
            elsif ( !$exact || !defined $part->{gone} )     { $all = $all->join( $self->_each( $part->{node} ) ) }
            else                                            { $all = $all->join( $self->_at( $part, $k - $part->{at} ) ) }
        }
        return [ $laid->{least} > $k ? $all : $all->join($UNDEF) ];
    }
    # _at($part, $n) -> what the value at an index of an array or a list is.
    method _at ( $part, $n ) {
        my $is = $part->{is};
        return $self->_each( $part->{node} ) if $is->may_be('several') || $is->leads_anywhere;
        my $all = $n ? $NONE : $is->single;
        for my $c ( $is->places ) {
            my $of = $part->{node}->operation eq 'ArgsSource' ? $self->_argument( $c, $n + $part->{gone} ) : $self->_held( $c, $n );
            $all = $all->join($of);
        }
        return $all;
    }
    # _held($c, $n) -> what the element of an array at that index may be, that is there.
    method _held ( $c, $n ) {
        return $self->_each_of($c) if $is_hash[$c] || $self->_is_shifted($c);
        my $all = $self->_ask($unknown);
        for my $p ( $self->_at_index( $c, $n ) ) {
            $all = $all->join( $self->_ask($p) );
            $all = $all->join( $self->_has($_) ) for $self->_ask( $p + $STANDS )->places;
        }
        return $all;
    }
    # _at_index($c, $n) -> the places that may be the element at that index.
    method _at_index ( $c, $n ) {
        $self->_ask($c);
        my $p = $place{"in $c $n"};
        return ( defined $p ? $p : (), grep { $from[$_] <= $n } ( $rests[$c] // [] )->@* );
    }

    # _lay($c, $laid, %how): the values of a list become elements of an array, by their index. `from`: those from
    # that index on; `sub` writes them; `lends`: an element is the variable itself, `both`: its value as well;
    # `only` { those elements of a list of arguments }, `has` { element => [ its type, what it stands for, their type ] }.
    method _lay ( $c, $laid, %how ) {
        my $first = $how{from} // 0;
        $self->_shorter( $c, $laid->{least} > $first ? $laid->{least} - $first : 0 ) if $list[$c];
        for my $part ( $laid->{parts}->@* ) {
            next if $part->{converted};
            my ( $node, $is, $exact ) = $part->@{qw(node is exact)};
            my $at = $part->{at} - $first;
            if ( !$part->{many} ) {
                next if $at < 0 && $exact;
                my $p = $self->_nth_place( $c, $at < 0 ? 0 : $at, $exact );
                my $named = $how{lends} ? _untested($node) : $node;
                if ( $how{lends} && $self->_is_place($named) ) {
                    $self->_stand( $p, Chalk::IR::Analysis::Flow::Type->container( $self->_places_of($named) ) );
                    # (an element that is not there is undef; and T1 does not mark one in an arm of a list)
                    if ( !$how{both} && $node->can('place') && $node->place ) {
                        $self->_put( $p, $UNDEF, $how{sub} ) if $is->may_be('Undef');
                        next;
                    }
                }
                elsif ( $how{lends} && $node->operation eq 'TernaryExpr' ) { $self->_stand_for_arms( $p, $node ) }
                $self->_put( $p, $is, $how{sub} );
                next;
            }
            if ( $part->{list} && !$how{lends} ) {
                my $known = $part->{list};
                for my $k ( 0 .. $known->at->$#* ) { $self->_put( $self->_nth_place( $c, $at + $k < 0 ? 0 : $at + $k, $exact ), $known->at->[$k], $how{sub} ) if $at + $k >= 0 || !$exact }
                my $after = $at + $known->at->@*;
                $self->_put( $self->_rest( $c, $after < 0 ? 0 : $after < $POSITIONS ? $after : $POSITIONS ), $known->rest, $how{sub} ) if !$known->rest->is_none;
                next;
            }
            my $rest   = $self->_rest( $c, $at < 0 ? 0 : $at < $POSITIONS ? $at : $POSITIONS );
            my $single = $is->single;
            $self->_stand_for_arms( $rest, $node ) if $how{lends} && $node && $node->operation eq 'TernaryExpr';
            if ( $how{lends} && $node && $self->_passes_on($node) ) {
                $self->_stand_for_each( $rest, $node );
                $self->_put( $rest, $self->_each($node), $how{sub} );
                next;
            }
            $self->_put( $rest, $single, $how{sub} ) if !$single->is_none && !$is->may_be('several');
            if ( $is->may_be('several') || $is->leads_anywhere || !defined $part->{gone} ) {
                my @of = $how{lends} && $self->_lends($node) ? $self->_containers( $self->_container( $node->inputs->[ $node->operation eq 'Slice' ? -1 : 0 ] ) ) : $how{lends} ? $self->_containers( $is->as_list ) : ();
                for my $of (@of) {
                    my $each = $of == $unknown ? $unknown : $self->_element( $of, undef );
                    $self->_stand( $rest, Chalk::IR::Analysis::Flow::Type->container($each) );
                }
                $self->_put( $rest, $self->_each($node), $how{sub} ) if !@of || $how{both};
                # (an element that is not there is undef)
                $self->_put( $rest, $UNDEF, $how{sub} ) if @of && $node->operation eq 'Slice';
                next;
            }
            $at -= $part->{gone};
            for my $from ( $is->places ) {
                $self->_ask($from);
                if ( $is_hash[$from] || $self->_is_shifted($from) && $node->operation ne 'ArgsSource' ) {
                    if ( $how{lends} ) { $self->_stand( $rest, Chalk::IR::Analysis::Flow::Type->container( $self->_element( $from, undef ) ) ) }
                    $self->_put( $rest, $self->_each_of($from), $how{sub} ) if !$how{lends} || $how{both} || $is_hash[$from];
                    next;
                }
                my @all = ( $elements[$from] // [] )->@*;
                for my $e (@all) {
                    next if $how{only} && !$how{only}{$e};
                    my $n = $at + ( $some[$e] ? $from[$e] : $key[$e] );
                    next if $n < 0 && $exact && !$some[$e];
                    my $p = $self->_nth_place( $c, $n < 0 ? 0 : $n, $exact && !$some[$e] );
                    my $of = $how{has} ? $how{has}{$e} : undef;
                    $self->_put( $p, $of ? $of->[0]->join( $of->[2] ) : $self->_ask($e), $how{sub} );
                    next if !$how{lends};
                    my $others = $of ? $of->[1] : $self->_ask( $e + $STANDS );
                    $self->_stand( $p, $others );
                    if ( $how{both} && !$of ) { $self->_put( $p, $self->_has($_), $how{sub} ) for $others->places }
                    $self->_stand( $p, Chalk::IR::Analysis::Flow::Type->container($e) ) if !$list[$from];
                }
            }
        }
        return;
    }
    # _untested($node) -> what was tested: the variable is the same one.
    sub _untested ($node) {
        $node = $node->inputs->[0] while $node->operation eq 'Pi';
        return $node;
    }
    # _stand($element, $is): in a list, it is one of the variables at those places.
    method _stand ( $p, $is ) {
        return if $is->is_none || $is->leads_anywhere;
        $self->_give( $p + $STANDS, $is );
        $self->_give( $in[$p] + $STANDS, $is );
        return;
    }

    # _each($node) -> what each value is that an operand of a list gives.
    method _each ($node) {
        if ( $node->operation eq 'Call' && $node->lists_a_hash ) { return $self->_lends($node) ? $self->_contents( $self->_container( $node->inputs->[0] ) ) : $ties ? $SCALAR : $STR }
        my $is = $self->_ask_node($node);
        return $is->may_be('several') ? $self->_each_listed($node) // $SCALAR : $self->_each_in($is);
    }
    # _each_listed($node) -> what each value is of the list that an operation gives; undef where nothing says.
    method _each_listed ($node) {
        return if $ties || $uncertain && $uncertain == $node;
        my @in = $node->inputs->@*;
        my $is = $NONE;
        if ( $node->operation eq 'Repeat' ) {
            $is = $is->join( $self->_each($_) ) for $self->_repeated($node)->@*;
            return $is->is_none ? undef : $is;
        }
        if ( $node->operation eq 'Slice' ) {
            if ( defined $node->index_count ) { for my $at ( $node->index_count .. $#in ) { $is = $is->join( $self->_each( $in[$at] ) ) } }
            else                              { $is = $self->_contents( $self->_container( $in[-1] ) ) }
            return $is->join($UNDEF);
        }
        if ( my $list = $self->_list_given( $node, $node ) ) { return $list->each }
        return if $node->operation ne 'Call' || !$node->is_builtin;
        my $declared = $self->_declarations($node) // return;
        for my $one ( $declared->@* ) {
            my $of = $one->{attributes}{elements};
            if ( !defined $of ) {
                my $returns = $one->{returns} // next;
                for my $type ( $returns->@* ) { return Chalk::IR::Analysis::Flow::Type->declared( $type->[1] ) if ref $type && $type->[0] eq 'List' }
                next;
            }
            return $self->_contents( $self->_container( $in[0] ) ) if $of eq 'container';
            next if $of eq 'result';
            # (the names of a hash, else)
            return $STR if $of ne 'list';
            $is = $is->join( $self->_each($_) ) for @in;
            return $is;
        }
        return;
    }
    # _each_in($type) -> what each value of a list of that type is.
    method _each_in ($is) {
        return $SCALAR if $is->may_be('several');
        return $is     if !$is->may_be('container');
        return $SCALAR if $is->leads_anywhere;
        my $all = $is->single;
        $all = $all->join( $self->_each_of($_) ) for $is->places;
        return $all;
    }
    # _each_of($c) -> the same of an array or a hash, which has its keys too.
    method _each_of ($c) {
        my $is = $self->_contents( Chalk::IR::Analysis::Flow::Type->container($c) );
        return $is_hash[$c] ? $is->join($STR) : $is;
    }
    # _stand_for_arms($p, $choice): the place stands for each variable that the choice may give.
    method _stand_for_arms ( $p, $choice ) {
        for my $k ( 1, 2 ) {
            my $arm = _untested( $choice->inputs->[$k] );
            if    ( $arm->operation eq 'TernaryExpr' ) { $self->_stand_for_arms( $p, $arm ) }
            elsif ( $self->_is_place($arm) )           { $self->_stand( $p, Chalk::IR::Analysis::Flow::Type->container( $self->_places_of($arm) ) ) }
        }
        return;
    }

    # _passes_on($node) -> does the call give the items of its list themselves, in another order or a part of them?
    method _passes_on ($node) {
        return false if $node->operation ne 'Call' || !$node->is_builtin;
        my $as = $self->_declarations($node) // return false;
        for my $one ( $as->@* ) { return true if ( $one->{attributes}{elements} // '' ) eq 'list' }
        return false;
    }
    # _stand_for_each($p, $node): the place stands for each variable that an operand of a list may give.
    method _stand_for_each ( $p, $node ) {
        $node = _untested($node);
        if    ( $node->operation eq 'TernaryExpr' ) { $self->_stand_for_arms( $p, $node ) }
        elsif ( $self->_is_place($node) )           { $self->_stand( $p, Chalk::IR::Analysis::Flow::Type->container( $self->_places_of($node) ) ) }
        elsif ( $self->_passes_on($node) )          { $self->_stand_for_each( $p, $_ ) for grep { defined } $node->inputs->@* }
        elsif ( $self->_ask_node($node)->may_be('container') || $self->_lends($node) ) {
            # (its elements may stand for others in turn)
            for my $c ( $self->_containers( $self->_container($node) ) ) {
                if ( $c == $unknown ) { $self->_stand( $p, Chalk::IR::Analysis::Flow::Type->container($c) ); next }
                $self->_stand( $p, Chalk::IR::Analysis::Flow::Type->container( $self->_element_places( $c, undef ) ) );
            }
        }
        return;
    }

    # _lends($node) -> does the call, or a slice, give the elements of its array or hash themselves, not copies?
    method _lends ($node) {
        return !defined $node->index_count if $node->operation eq 'Slice';
        return false if $node->operation ne 'Call' || !$node->is_builtin;
        my $as = $self->_declarations($node) // return false;
        # (`values` in scalar context, a number, is declared apart)
        for my $one ( $as->@* ) { return true if ( $one->{attributes}{elements} // '' ) eq 'container' }
        return false;
    }
    # _contents($containers) -> what an element of them is, that is there.
    method _contents ($of) {
        return $SCALAR if $of->leads_anywhere;
        my $is = $of->is_none ? $NONE : $self->_ask($unknown);
        $is = $is->join( $self->_of_tie('FETCH') ) if $ties && grep { $self->_is_so( $_ + $TIED ) } $of->places, $unknown;
        for my $c ( $of->places ) {
            $is = $is->join( $self->_ask($c) )->join( $self->_ask( $c + $ALWAYS ) )->join( $self->_ask( $unknown + $ALWAYS ) );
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
        my $does = $self->_moves($m) // return ();
        return ( $self->_container( $m->inputs->[0] ), $does->{grows} );
    }
    # _moves($builtin) -> what TypeLibrary says it does to the array it is given; undef of a scalar moves nothing.
    method _moves ($call) {
        my $does = Chalk::Grammar::Perl::TypeLibrary::moves( $call->name ) // return;
        return $does->{empties} && !( $call->inputs->@* && $self->_is_whole_target( $call->inputs->[0] ) ) ? undef : $does;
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
            if ( $target->operation eq 'Slice' ) {
                $self->_holes( $self->_container( $target->inputs->[-1] ), $sub ) if ( $target->kind // '' ) eq 'array';
                next;
            }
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
        elsif ( $self->_blocks($node)->@* ) {
            my $i = $self->_number($node);
            for my $block ( $self->_blocks($node)->@* ) {
                $self->_wake( $ran_item{$i} //= $self->_new_item ) if !$ran[$i]{$block}++;
                $self->_runs( $sub, $block );
                $self->_give( $self->_context( $block, 'scalar' ), $INT );
            }
        }
        elsif ( $op eq 'LocalAlias' ) {
            my $p = $self->_place( 'our $main::' . $node->name );
            $self->_give( $p, $SCALAR );
            # (the name is the variable that it stands for, to a sub that writes it)
            my $of = $self->_ask_node( $in[0] );
            if ( $of->leads_anywhere ) { $self->_give( $p + $STANDS, Chalk::IR::Analysis::Flow::Type->container($unknown) ) }
            else                       { $self->_give( $p + $STANDS, Chalk::IR::Analysis::Flow::Type->container( $of->places ) ) }
        }
        elsif ( $op eq 'Assign' && defined $node->targets ) {
            my @value = splice @in, $node->targets;
            my $k     = 0;
            $k++ while $k < @in && !$self->_is_whole_target( $in[$k] );
            my $slot = $self->_slot( \@in, $k );
            my $laid = $k < @in ? $self->_laid( \@value, $node ) : undef;
            if ($laid) {
                for my $to ( $self->_containers( $self->_container( $in[$k] ) ) ) {
                    if ( $to == $unknown || !defined $slot ) {
                        $self->_shorter( $to, 0 ) if $list[$to];
                        $self->_fill( [$to], $self->_each($_), $sub ) for @value;
                    }
                    elsif ( !$is_hash[$to] )   { $self->_lay( $to, $laid, from => $slot, sub => $sub ) }
                    else                       { $self->_pair( $to, $laid, $slot, $sub ) }
                }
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
        my $does = $self->_moves($node);
        if ($does) {
            my $of = $self->_container($what);
            my @to = $self->_containers($of);
            if ( ( $does->{takes} || $does->{adds} ) && !$does->{grows} && !( $self->_shifts_args($node) && defined $self->_shifted_off($node) ) ) { $self->_give( $_ + $SHIFTS, $INT ) for @to }
            for my $in ( $self->_added( $node, $does ) ) { $self->_fill( \@to, $self->_each($in), $sub ) }
            $self->_holes( $of, $sub ) if $does->{holes};
        }
        # (a handle on a scalar: what is printed to it goes there, whenever that is)
        if ( ( $node->builtin_kind // '' ) eq 'opens' && $node->inputs->$#* == 2 && !( $node->inputs->[1]->operation eq 'Constant' && $node->inputs->[1]->value =~ /\A\s*<(?!\+)/ ) ) {
            $self->_give( $_ + $ALWAYS, $STR ) for $self->_containers( $self->_input( $node, 2 ) );
        }
        if ( $node->is_tie_builtin ) {
            my @tied = $self->_is_place($what) ? $self->_places_of($what) : $self->_containers( $self->_container($what) );
            $self->_give( $_ + $TIED, $INT ) for @tied;
        }
        if ( $node->blesses ) {
            my $by = $node->inputs->$#* ? $self->_input( $node, 1 ) : $STR;
            # (a value that is no text names one as well: undef is main)
            my $is = $STR->holds($by) ? $STR->named_like($by) : $STR;
            if ( !$by->is_none ) { $self->_give( $_ + $BLESSED, $is ) for $self->_containers( $self->_input( $node, 0 ) ) }
        }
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
    # --- CALLS --------------------------------------------------------------------

    # _run($call, $sub): the subs that it may run, there, with its arguments and in its context.
    # shortcut: one that is not read may write any place, and call any sub; what it is given would say less.
    method _run ( $call, $sub ) {
        my $i    = $self->_number($call);
        my $item = $ran_item{$i} //= $self->_new_item;
        my %laid;
        for my $s ( $self->_subs($call)->@* ) {
            if ( !$ran[$i]{$s}++ ) {
                $self->_wake($item);
                $sites{$s}{$i} = true;
                $self->_wake( $site_item{$s} ) if $site_item{$s};
            }
            next if !$self->_runs_one( $sub, $s );
            $self->_pass( $call, $s, \%laid ) if $call->is_sub_call;
            $self->_give( $self->_context( $s, $_ ), $INT ) for $self->_contexts( $call, $sub );
        }
        return;
    }
    # _runs_one($sub, $s): the one runs the other, or code that is not read -> has it arguments to be given?
    method _runs_one ( $sub, $s ) {
        return false if $s eq $PERLS;
        $self->_runs( $sub, $s );
        if ( $s eq $NOT_READ ) {
            $self->_give( $unknown + $ALWAYS, $SCALAR );
            $self->_open;
            return false;
        }
        $hands_on{$s} //= $self->_job( '_hand_on', $s ) if $s eq $ANY_CODE || $s eq $ANY_NAME;
        return true;
    }
    # _stands_for($any) -> [ the subs ].
    method _stands_for ($any) {
        return $self->_named_subs if $any eq $ANY_NAME;
        my @of = map { $code_at{$_} // $NOT_READ } $self->_ask($any_code)->places;
        return \@of;
    }
    # _hand_on($any): what it is given, and the contexts it is called in, to each sub that it stands for.
    # A sub that was given all of it before is given the arguments that have grown.
    method _hand_on ($any) {
        my $from = $self->_args($any);
        $self->_ask($from);
        my $last = $handed{$any} //= { how => '', each => {}, to => {} };
        my @in   = grep { $self->_is_so( $self->_context( $any, $_ ) ) } qw(list scalar void);
        my $few  = $least[$from] // 'none';
        my $how  = join ' ', $few, $self->_is_shifted($from) ? 'shifted' : 'in place', $self->_is_so( $self->_sub_item($any) ) ? 'any time' : 'when called', @in;
        my ( %grown, %each );
        for my $e ( ( $elements[$from] // [] )->@* ) {
            my $stands = $self->_ask( $e + $STANDS );
            my $its    = $NONE;
            $its = $its->join( $self->_has($_) ) for $stands->places;
            my @is  = ( $self->_ask($e), $stands, $its );
            my $was = $last->{each}{$e};
            $grown{$e} = true if !$was || grep { $is[$_] != $was->[$_] } 0 .. 2;
            $each{$e} = \@is;
        }
        my $anew = $how ne $last->{how};
        my %to;
        for my $s ( $self->_stands_for($any)->@* ) {
            if ( !$run_as{$s}{$any} ) {
                $run_as{$s}{$any} = true;
                $self->_wake( $site_item{$s} ) if $site_item{$s};
            }
            my $all = $anew || !$last->{to}{$s};
            next if !$self->_runs_one( $any, $s ) || !defined $least[$from];
            $to{$s} = true;
            next if !$all && !%grown;
            my $gone = $takes_self{$s} ? 1 : 0;
            if ($gone) { $self->_put( $self->_place("my $s \$self"), $self->_argument( $from, 0 ), undef ) }
            my $has  = $least[$from] > $gone ? $least[$from] - $gone : 0;
            my %list = ( is => Chalk::IR::Analysis::Flow::Type->container($from), many => true, at => 0, exact => true, gone => $gone );
            $self->_lay( $self->_args($s), { least => $has, parts => [ \%list ] }, lends => true, both => true, has => \%each, only => $all ? undef : \%grown );
            for my $n ( sort keys( ( $pairs_from{$s} // {} )->%* ) ) {
                my $c = $self->_named( $s, $n );
                $self->_put( $self->_element( $c, undef ), $self->_each_of($from), undef );
                $self->_gives_only( $c, {} );
            }
            $self->_give( $self->_context( $s, $_ ), $INT ) for @in;
        }
        $handed{$any} = { how => $how, each => \%each, to => \%to };
        return $NONE;
    }
    # _is_there_unset($variable, $uses): may one of these uses come before the first store? One in the sub that declares
    # it says so; which sub that is, of those that use it, T1 does not say.
    method _is_there_unset ( $p, $uses ) {
        my %in;
        for my $use ( $uses->@* ) { push $in{ $home[ $self->_number($use) ] }->@*, $use }
        my @subs = sort { length $a <=> length $b || $a cmp $b } keys %in;
        # (the main program, or the one that the others are anonymous subs of)
        my ($outer) = grep { my $s = $_; $s =~ /::__PROGRAM__\z/ || !grep { $_ ne $s && index( $_, "${s}::__ANON__" ) != 0 } @subs } @subs;
        return $self->_is_way_without_store( $p, $in{$outer} ) if defined $outer;
        return !grep { !$self->_is_way_without_store( $p, $in{$_} ) } @subs;
    }
    # _is_way_without_store($variable, $uses): is there a way from the start of their sub to one of them that goes by no
    # store?
    method _is_way_without_store ( $p, $uses ) {
        my %seen;
        my @look = $uses->@*;
        while (@look) {
            my $at = pop @look;
            my @before = $at->operation eq 'Phi' ? $at->inputs->@* : $at->mem_in;
            # (one that says no memory is there where what uses it is)
            if ( !blessed( $before[0] ) ) { @before = map { $_->mem_in // $_ } grep { defined $number{ refaddr($_) } } $at->consumers->@* }
            for my $m ( grep { blessed($_) && defined $number{ refaddr($_) } && !$seen{ refaddr($_) }++ } @before ) {
                return true if $m->operation eq 'MemStart';
                next if ( $m->operation eq 'Assign' || $m->operation eq 'EntryWrite' ) && grep { $_->operation eq 'LexicalAccess' && $self->_variable($_) == $p } $m->inputs->@[ 0 .. ( $m->operation eq 'Assign' && $m->targets || 1 ) - 1 ];
                push @look, $m;
            }
        }
        return false;
    }
    # _early($place, $store) -> Undef into a variable that a sub may read before the first write to it in the sub that
    # declares it: a named sub is there from the start, and may be called above the `my`.
    method _early ( $p, $store ) {
        return $NONE if $read_early{$p};
        my @look = ($store);
        my %seen;
        while (@look) {
            my $at = pop @look;
            my @before;
            if ( $at->operation eq 'Phi' ) { @before = $at->inputs->@* }
            else                           { push @before, $at->mem_in }
            for my $from (@before) {
                # (an object that is not made yet has no field to read)
                next if !blessed($from) || $seen{ $self->_number($from) }++ || $from->operation eq 'NewObject';
                if ( $from->operation eq 'MemStart' ) {
                    my $sub = $home[ $self->_number($from) ];
                    $self->_ask( $site_item{$sub} //= $self->_new_item );
                    my @as = $sub;
                    push @as, sort keys( ( $run_as{$sub} // {} )->%* );
                    # (one of them may stand for the other)
                    for my $as (@as) {
                        $self->_ask( $site_item{$as} //= $self->_new_item );
                        push @as, grep { my $any = $_; !grep { $_ eq $any } @as } sort keys( ( $run_as{$as} // {} )->%* );
                    }
                    push @look, map { $nodes[$_] } sort { $a <=> $b } map { keys( ( $sites{$_} // {} )->%* ) } @as;
                    next;
                }
                next if grep { my $w = $_->[0]; $self->_is_place($w) && $w->operation eq 'LexicalAccess' && $self->_variable($w) == $p } $self->_written($from);
                push @look, $from;
                next if $from->operation ne 'Call';
                my $i = $self->_number($from);
                $self->_ask($i) if !$reached[$i];
                next if !$reached[$i];
                for my $sub ( $self->_ran($from)->@* ) {
                    next if !$self->_may_write( $sub, $p + $STANDS );
                    $self->_put( $p, $UNDEF, undef );
                    $read_early{$p} = true;
                    return $NONE;
                }
            }
        }
        return $NONE;
    }
    # _early_field($place, $init): the same of a field, which DESTROY may read too, where new died before it was set.
    method _early_field ( $p, $init ) {
        for my $sub ( map { ( $methods{$_} // [] )->@* } qw(DESTROY AUTOLOAD) ) { $self->_put( $p, $UNDEF, undef ) if $self->_may_write( $sub, $p + $STANDS ) }
        return $self->_early( $p, $init );
    }
    # _ran($call) -> [ the subs that it may run ], as far as is known.
    method _ran ($call) {
        my $i = $self->_number($call);
        $self->_ask( $ran_item{$i} //= $self->_new_item );
        return [ sort keys( ( $ran[$i] // {} )->%* ) ];
    }
    # _open: code that is not read may call every sub, with anything.
    method _open () {
        return if $opened;
        $opened = true;
        $self->_from_outside( $_, $SCALAR ) for sort keys $graphs->%*;
        return;
    }
    # _from_outside($sub, $type): a call that is not in the program gives it values of that type.
    method _from_outside ( $sub, $is ) {
        my $c = $self->_args($sub);
        $self->_put( $self->_rest( $c, 0 ), $is, undef );
        $self->_shorter( $c, 0 );
        for my $n ( sort keys( ( $pairs_from{$sub} // {} )->%* ) ) {
            $self->_put( $self->_element( $self->_named( $sub, $n ), undef ), $is, undef );
            $self->_gives_only( $self->_named( $sub, $n ), {} );
        }
        $self->_put( $self->_place("my $sub \$self"), $is, undef ) if $takes_self{$sub};
        $self->_give( $self->_context( $sub, $_ ), $INT ) for qw(list scalar void);
        return;
    }
    # _args($sub) -> the list of what its calls pass it; _named($sub, $n) -> the hash of those from an index on.
    method _args ($sub) {
        my $c = $self->_place("args $sub");
        $list[$c] = true;
        return $c;
    }
    method _named ( $sub, $n ) {
        my $c = $self->_place("args $sub from $n");
        $is_hash[$c] = true;
        return $c;
    }
    # _context($sub, $which) -> the item that says it is called in that context.
    method _context ( $sub, $which ) { return $context{"$sub $which"} //= $self->_new_item }
    # _contexts($call, $sub) -> those of a call: its own, or where it is returned those of the sub it is in.
    method _contexts ( $call, $sub ) {
        return $call->want if !$self->_is_as_called($call);
        return 'scalar' if $call->is_builtin;
        # (no sub at all: the wire does not say, so any)
        return qw(list scalar void) if $sub =~ /(?:\A|::)__PROGRAM__\z/;
        return grep { $self->_is_so( $self->_context( $sub, $_ ) ) } qw(list scalar void);
    }

    # _is_as_called($call) -> has it the context that its own sub was called in?
    method _is_as_called ($call) { return !defined $call->want || $call->want !~ /\A(?:list|scalar|void)\z/ }

    # _lists_its_object($kind, $first) -> does a call of that kind, with that first operand, give a method its object in a
    # list, whose other values are arguments?
    method _lists_its_object ( $kind, $first ) {
        return $kind ne 'method' && $kind ne 'dynamic_method' && $self->_ask_node($first)->may_be( 'several', 'container' );
    }

    # _pass($call, $sub, \%laid): its arguments join those of the sub; { how many operands are none => where the others are }.
    method _pass ( $call, $sub, $laid_so ) {
        my @in   = $call->inputs->@*;
        my $kind = $call->dispatch_kind;
        my $more = 0;
        shift @in if $kind eq 'indirect';
        splice @in, 1, 1 if $kind eq 'dynamic_method';
        if ( $takes_self{$sub} && @in ) {
            my $listed = $self->_lists_its_object( $kind, $in[0] );
            # (a list may be empty: then the next operand has it)
            for my $node (@in) {
                my $is = $self->_each($node);
                $self->_put( $self->_place("my $sub \$self"), $is, undef ) if !$is->is_none;
                last if !$listed || !$self->_ask_node($node)->may_be( 'several', 'container' );
            }
            # (each argument is one place before its value)
            if   ($listed) { $more = -1 }
            else           { shift @in }
        }
        # (a class's new that B::SoN knows has the names beside the values)
        if ( $call->param_names->@* ) {
            my $c = $self->_named( $sub, 1 );
            my %last;
            $last{ $call->param_names->[$_] } = $self->_ask_node( $in[$_] ) for 0 .. $#in;
            return if grep { $_->is_none } values %last;
            $self->_put( $self->_element( $self->_args($sub), 0 ), $self->_receiver($call), undef );
            # (after a list no name is beside its value: each may have any)
            if ( grep { $_->may_be( 'several', 'container' ) } values %last ) {
                my $any = $STR->join($UNDEF);
                $any = $any->join( $self->_each($_) ) for @in;
                $self->_fill( [$c], $any, undef );
                return;
            }
            $self->_put( $self->_element( $c, $_ ), $last{$_}, undef ) for sort keys %last;
            $self->_gives_only( $c, \%last );
            return;
        }
        my $as   = scalar @in;
        $laid_so->{$as} = $self->_laid( \@in, $call ) if !exists $laid_so->{$as};
        # (each sub converts its own)
        my $laid = $laid_so->{$as} // return;
        for my $part ( $laid->{parts}->@* ) { delete $part->{converted} }
        # (the class of such a new is its first argument)
        if ( $kind eq 'method' && $self->_names_its_class($call) ) {
            $more = 1;
            $self->_put( $self->_element( $self->_args($sub), 0 ), $self->_receiver($call), undef );
        }
        for my $part ( $laid->{parts}->@* ) {
            my $as = $reads_only{ "$sub " . ( $part->{at} + $more ) } // next;
            $self->_put( $self->_element( $self->_args($sub), $part->{at} + $more ), $READ_AS{$as}, undef );
            $part->{converted} = true if defined $self->_converted( $call, $part, $more );
        }
        $self->_lay( $self->_args($sub), $laid, from => -$more, lends => true, both => true );
        for my $n ( sort keys( ( $pairs_from{$sub} // {} )->%* ) ) {
            my $c = $self->_named( $sub, $n );
            my $keys = $self->_pair( $c, $laid, $n - $more, undef );
            $self->_gives_only( $c, $keys ) if $keys;
        }
        # (`&f;` hands on the array itself, for the sub to change)
        if ( $call->shares_args ) {
            my $own = $self->_args( $home[ $self->_number($call) ] );
            $self->_put( $self->_rest( $own, 0 ), $hands_on{$sub} ? $SCALAR : $self->_each_of( $self->_args($sub) ), $sub );
        }
        return;
    }

    # --- A PARAMETER THAT IS ONLY READ, as a number or as text, is one: the call converts what is none.
    #
    # Not a reference, which would be gone before the sub is done with what it read of it; nor what comes out of a
    # list. The sub gets these as they are, and converts them itself.

    # _converted($call, $part, $more) -> which operand of the call a part of its list is, if the call converts it for
    # each sub that it may run; undef where it does not. $more: the sub has so many arguments before the first.
    method _converted ( $call, $part, $more ) {
        return if $part->{many} || !$part->{exact} || !$PLAIN->holds( $part->{is} );
        my $n = $part->{at} + $more;
        my %as;
        for my $sub ( $self->_subs($call)->@* ) { $as{ $reads_only{"$sub $n"} // '' } = true }
        return if keys %as != 1 || $as{''};
        # (the code and the name of a method are operands, too)
        my $kind  = $call->dispatch_kind;
        my @found = grep { $call->inputs->[$_] == $part->{node} && !( $kind eq 'indirect' && $_ == 0 || $kind eq 'dynamic_method' && $_ == 1 ) } 0 .. $call->inputs->$#*;
        return @found ? $found[0] : undef;
    }
    # conversions -> [ [ $call, $k, 'Num' or 'Str' ], ... ]: the operands that the calls convert, as their type is
    # another.
    method conversions () {
        my @all;
        for my $i ( 0 .. $#nodes ) {
            my $call = $nodes[$i];
            next if $call->operation ne 'Call' || !$call->is_sub_call || $call->param_names->@* || !$reached[$i];
            my $subs = $self->_subs($call);
            next if !$subs->@*;
            my $first = $subs->[0];
            my @in    = $call->inputs->@*;
            my $kind  = $call->dispatch_kind;
            shift @in if $kind eq 'indirect';
            splice @in, 1, 1 if $kind eq 'dynamic_method';
            my $more = $kind eq 'method' && $self->_names_its_class($call) ? 1 : 0;
            if ( $takes_self{$first} && @in ) {
                if   ( $self->_lists_its_object( $kind, $in[0] ) ) { $more = -1 }
                else                                              { shift @in }
            }
            my $laid = $self->_laid( \@in, $call ) // next;
            for my $part ( $laid->{parts}->@* ) {
                my $k = $self->_converted( $call, $part, $more ) // next;
                my $as = $reads_only{ "$first " . ( $part->{at} + $more ) };
                push @all, [ $call, $k, $as ] if !$READ_AS{$as}->holds( $part->{is} );
            }
        }
        return \@all;
    }
    # _find_only_read: all of them start as only read, and are taken out until nothing changes.
    method _find_only_read () {
        my ( %mentions, %other );
        for my $i ( grep { $nodes[$_]->operation eq 'ArgsSource' } 0 .. $#nodes ) {
            my $sub = $home[$i];
            for my $r ( $readers[$i]->@* ) {
                my $node = $nodes[$r];
                if ( $node->operation eq 'Assign' && $node->record ) {
                    my $targets = $node->targets // 1;
                    for my $n ( 0 .. $targets - 1 ) { push $mentions{"$sub $n"}->@*, [ $r, $self->_number( $node->inputs->[$n] ) ] if $node->inputs->[$n]->operation eq 'LexicalAccess' && $node->inputs->[$n]->sigil eq '$' }
                    next;
                }
                next if $node->operation eq 'Count';
                my $n = $self->_shifts_args($node) ? $self->_gone_at($node) : undef;
                if ( defined $n ) { push $mentions{"$sub $n"}->@*, [ -1, $r ] }
                else              { $other{$sub} = true }
            }
        }
        for my $i ( grep { $nodes[$_]->operation eq 'Parameter' && $nodes[$_]->sigil eq '$' } 0 .. $#nodes ) {
            my $at = "$home[$i] " . $nodes[$i]->index;
            push $mentions{$at}->@*, defined $nodes[$i]->default_when ? [ -1, undef ] : [ -1, $i ];
        }
        my %uses;    # "SUB N" -> [ what each use of it reads it as: a type, or the "SUB N" that it is handed to ]
        for my $at ( sort keys %mentions ) {
            next if $other{ $at =~ s/ [0-9]+\z//r };
            my $all = $self->_uses( $mentions{$at} ) // next;
            $uses{$at} = $all if $all->@*;
        }
        for my $as (qw(Num Str)) {
            my %only = map { ( $_ => true ) } keys %uses;
            my $more = true;
            while ($more) {
                $more = false;
                for my $at ( sort keys %only ) {
                    next if !grep { $_ ne $as && !$only{$_} } $uses{$at}->@*;
                    delete $only{$at};
                    $more = true;
                }
            }
            # (some use must say it: two subs that only call each other read nothing)
            my %said;
            $more = true;
            while ($more) {
                $more = false;
                for my $at ( sort keys %only ) {
                    next if $said{$at} || !grep { $_ eq $as || $said{$_} } $uses{$at}->@*;
                    $said{$at} = $more = true;
                }
            }
            $reads_only{$_} = $as for keys %said;
        }
        return;
    }
    # shortcut: the left side of a match and a part of a string read text, too, and are taken as reads of the value
    # as it is; add them when a type that is too wide for it costs something
    # _uses(\@values) -> what reads them, each a [ node that gives the value, its number ], and the variables they are
    # put in: 'Num', 'Str', or the parameter that they are handed to; undef where one takes the value as it is.
    method _uses ($values) {
        my ( @uses, %seen );
        my @look = $values->@*;
        while (@look) {
            my ( $from, $i ) = shift(@look)->@*;
            return if !defined $i;
            next if $seen{$i}++;
            my $node = $nodes[$i];
            # (every use of the variable)
            if ( $node->operation eq 'LexicalAccess' ) {
                return if $node->shared || $node->is_location;
                my $p = $self->_variable($node);
                push @look, map { [ $from, $_ ] } grep { !$seen{$_} && $nodes[$_]->operation eq 'LexicalAccess' && $self->_variable( $nodes[$_] ) == $p } 0 .. $#nodes;
            }
            for my $r ( $readers[$i]->@* ) {
                next if $r == $from;
                my $reader = $nodes[$r];
                my $op     = $reader->operation;
                # (what only comes after it reads nothing)
                next if !_has_operand( $reader, $node );
                if ( $op eq 'Pi' ) { push @look, [ $from, $r ]; next }
                if ( $op eq 'Assign' && !$reader->record && ( $reader->targets // 1 ) == 1 && $reader->inputs->[1] == $node && $reader->inputs->[0]->operation eq 'LexicalAccess' && $reader->inputs->[0]->sigil eq '$' ) {
                    push @look, [ $r, $self->_number( $reader->inputs->[0] ) ], [ $from, $r ];
                    next;
                }
                my $as = $self->_read_as( $reader, $node ) // return;
                push @uses, $as;
            }
        }
        return \@uses;
    }
    sub _has_operand ( $reader, $node ) { return !!grep { blessed($_) && $_ == $node } $reader->inputs->@* }
    # _read_as($reader, $node) -> 'Num' or 'Str', or the parameter that it is handed to; undef where it is taken as it is.
    method _read_as ( $reader, $node ) {
        my $op = $reader->operation;
        if ( $op eq 'Coerce' ) {
            my $to = $reader->to_repr;
            return if !$READ_AS{$to} || $reader->to_bytes;
            for my $r ( grep { _has_operand( $nodes[$_], $reader ) } $readers[ $self->_number($reader) ]->@* ) { return if ( $self->_read_as( $nodes[$r], $reader ) // '' ) ne $to }
            return $to;
        }
        if ( $reader isa Chalk::IR::Node::BinOp ) {
            return if _converts_by_hand($reader);
            my $as = Chalk::Grammar::Perl::TypeLibrary::reads_as( $reader->op_str, 'infix' );
            return $as if defined $as;
        }
        if ( $op eq 'Subscript' ) {
            return if $reader->inputs->[0] == $node;
            return ( $reader->kind // '' ) eq 'array' ? 'Num' : $ties ? undef : 'Str';
        }
        return if $op ne 'Call';
        return Chalk::Grammar::Perl::TypeLibrary::reads_as( $reader->name, 'named' ) if $reader->is_builtin;
        return if !$reader->is_sub_call || $reader->dispatch_kind ne 'direct' || $reader->param_names->@* || $reader->shares_args || $reader->xs;
        my @at = grep { $reader->inputs->[$_] == $node } 0 .. $reader->inputs->$#*;
        # (one that stands behind a list has no number)
        for my $k ( 0 .. $at[-1] ) {
            my $before = $reader->inputs->[$k];
            return if $MAY_GIVE_SEVERAL{ $before->operation } && !( $before->can('sigil') && $before->sigil eq '$' ) || $before->operation eq 'AliasList';
        }
        return if @at != 1;
        return $reader->name . " $at[0]";
    }
    # _converts_by_hand($operator) -> is one side of it a constant that leaves the other as it is, but for its type: 0 + $x?
    sub _converts_by_hand ($node) {
        for my $k ( 0, 1 ) {
            my $leaves = Chalk::Grammar::Perl::TypeLibrary::identity( $node->op_str, $k ) // next;
            my $one    = $node->inputs->[$k];
            $one = $one->inputs->[0] if $one->operation eq 'Coerce';
            return true if $one->operation eq 'Constant' && defined $one->value && $one->value eq $leaves;
        }
        return false;
    }

    # _gone_at($node) -> how many arguments were shifted off @_ where the node reads it, undef where that is not known.
    # (a record, `my (...) = @_`, has no memory: B::SoN makes one only where nothing in the sub may change @_)
    # _gone_at($node) -> the same for a node, which may have no memory of its own and stand right after such an operation.
    method _gone_at ($node) { return $node->operation eq 'Assign' && $node->record ? 0 : $self->_shifted_off( $node->mem_in // $node->control_in ) }
    # _shifted_off($memory) -> how many arguments were shifted off @_ there, where nothing but that and stores to
    # the sub's own variables and to elements come before, on every way there; else undef.
    method _shifted_off ($m) {
        return if !blessed($m);
        my $i = $self->_number($m);
        return $taken{$i} if exists $taken{$i};
        my $n = 0;
        while ( $m->operation ne 'MemStart' ) {
            if ( $m->operation eq 'Phi' && $m->region->operation ne 'Loop' ) {
                my ( $one, @other ) = map { $self->_shifted_off($_) // -1 } $m->inputs->@*;
                $n = $one < 0 || grep( { $_ != $one } @other ) ? undef : $n + $one;
                last;
            }
            if ( $self->_shifts_args($m) ) { $n++ }
            elsif ( $m->operation ne 'Pi' && ( $m->operation ne 'Assign' || grep { !$self->_moves_nothing( $m, $_ ) } $m->inputs->@[ 0 .. ( $m->targets // 1 ) - 1 ] ) ) { $n = undef; last }
            $m = $m->mem_in;
            if ( !blessed($m) ) { $n = undef; last }
        }
        return $taken{$i} = $n;
    }
    # _moves_nothing($assign, $target) -> is the store to a variable of the sub's own, or to one element?
    method _moves_nothing ( $m, $target ) {
        return $target->operation eq 'LexicalAccess' ? !$target->shared : !defined $m->targets && $target->operation eq 'Subscript';
    }
    method _shifts_args ($node) { return $node->operation eq 'Call' && ( $node->builtin_kind // '' ) eq 'takes_first' && $node->inputs->[0]->operation eq 'ArgsSource' }

    # _argument($args, $n) -> what the calls pass there: its value then, whatever @_ has later.
    method _argument ( $c, $n ) {
        my $all = $NONE;
        $all = $all->join( $self->_ask($_) ) for $self->_at_index( $c, $n );
        return $all;
    }
    # _may_lack($args, $n) -> may a call pass none there?
    method _may_lack ( $c, $n ) {
        $self->_ask($c);
        return defined $least[$c] && $least[$c] <= $n;
    }

    method _arguments ($node) { return Chalk::IR::Analysis::Flow::Type->container( $self->_args( $home[ $self->_number($node) ] ) ) }
    method _parameter ($node) {
        my $sub  = $home[ $self->_number($node) ];
        my $n    = $node->index;
        my $args = $self->_args($sub);
        return Chalk::IR::Analysis::Flow::Type->container( $self->_named( $sub, $n ) ) if $node->sigil eq '%';
        if ( $node->sigil eq '@' ) {
            my $c    = $self->_variable($node);
            my $part = { node => $node, is => Chalk::IR::Analysis::Flow::Type->container($args), many => true, at => 0, exact => true, gone => 0 };
            $self->_lay( $c, { least => 0, parts => [$part] }, from => $n );
            return Chalk::IR::Analysis::Flow::Type->container($c);
        }
        my $is   = $self->_argument( $args, $n );
        my $when = $node->default_when // return $is;
        my $lack = $self->_may_lack( $args, $n );
        if    ( $when eq 'false' )  { $lack ||= !$is->if_false->is_none; $is = $is->if_true }
        elsif ( $when ne 'absent' ) { $lack ||= !$is->if_undef->is_none; $is = $is->if_defined }
        return $lack ? $is->join( $self->_input( $node, 0 ) ) : $is;
    }
    method _wantarray ($node) {
        my $sub = $home[ $self->_number($node) ];
        # (nobody calls a program)
        return $UNDEF if $sub =~ /(?:\A|::)__PROGRAM__\z/;
        my $is  = $NONE;
        for my $each ( [ list => $TRUE ], [ scalar => $FALSE ], [ void => $UNDEF ] ) { $is = $is->join( $each->[1] ) if $self->_is_so( $self->_context( $sub, $each->[0] ) ) }
        return $is;
    }

    # _result_of($sub, $context) -> what a call of it gives there.
    method _result_of ( $sub, $which ) {
        return $which eq 'scalar' ? $SCALAR : $LIST if $sub eq $NOT_READ || $sub eq $PERLS;
        return $self->_ask( $result{"$sub $which"} //= $self->_job( '_result', $sub, $which ) );
    }
    # _given($call, @contexts) -> what the subs it may run give in these.
    method _given ( $call, @contexts ) {
        my $is = $NONE;
        # (a file handle has methods of perl's own; and one that is tied calls what its class has)
        if ( my $does = $self->_of_a_handle($call) ) {
            my $one = $ties ? undef
                : $does->{gives} ? Chalk::IR::Analysis::Flow::Type->named( $does->{gives}->@* )
                : $does->{as}    ? $self->_declared( Chalk::Grammar::Perl::CoreTable::declared( $does->{as} ) )
                :                  undef;
            $is = $is->join( $one // ( $_ eq 'scalar' ? $SCALAR : $LIST ) ) for @contexts;
        }
        my $any = $call->dispatch_kind eq 'method' && $self->_is_universal( $call->name ) ? Chalk::Grammar::Perl::TypeLibrary::universal( $call->name ) : undef;
        $is = $is->join( Chalk::Grammar::Perl::TypeLibrary::finds_a_method( $call->name ) ? $self->_can($call) : Chalk::IR::Analysis::Flow::Type->named( $any->@* ) ) if $any;
        for my $sub ( $self->_ran($call)->@* ) {
            for my $context (@contexts) {
                my $which = $context eq 'scalar' ? 'scalar' : 'list';
                $is = $is->join( $self->_result_of( $sub, $which ) );
            }
        }
        return $is;
    }
    # _of_a_handle($call) -> what TypeLibrary says of the method, if it is one of a file handle and called on what may
    # be one: a glob, or its name, which is a string that is not known to be the name of a class.
    method _of_a_handle ($call) {
        return if ( $call->dispatch_kind // '' ) ne 'method';
        my $does = Chalk::Grammar::Perl::TypeLibrary::of_a_handle( $call->name ) // return;
        my $on   = $self->_receiver($call);
        return $does if $on->may_be( 'Glob', 'GlobRef' ) || $on->may_be('(str)') && ( $on->names_any_class || !$on->classes );
        return;
    }
    # _can($call) -> what `can` gives: a reference to each sub that a call of that method may run, or a false value.
    method _can ($call) {
        my $none = $UNDEF->join($FALSE);
        my $what = $call->inputs->[1] // return $none;
        return $NONE if $self->_ask_node($what)->is_none;
        return $none->join( Chalk::IR::Analysis::Flow::Type->named('CodeRef') ) if !$whole;
        my @subs;
        if ( $what->operation ne 'Constant' || $uncertain && $uncertain == $what || $assigned{ $what->value } ) { @subs = $self->_named_subs->@* }
        else {
            my $classes = $self->_classes_called($call);
            @subs = map { $self->_find( $class_at{$_}, $what->value ) // () } $classes->@* if $classes;
            @subs = ( $methods{ $what->value } // [] )->@* if !$classes || @subs < $classes->@*;
            push @subs, $PERLS if Chalk::Grammar::Perl::TypeLibrary::universal( $what->value );
        }
        $none = $none->join( $self->_code($_) ) for @subs;
        return $none;
    }
    # _result($sub, $context) -> what its returns give there.
    method _result ( $sub, $context ) {
        my $is = $NONE;
        if ( $hands_on{$sub} ) {
            $is = $is->join( $self->_result_of( $_, $context ) ) for $self->_stands_for($sub)->@*;
            return $is;
        }
        for my $return ( grep { $_->operation eq 'Return' } $graphs->{$sub}->returns->@* ) {
            my $i = $self->_number($return);
            $self->_ask($i) if !$reached[$i];
            next if !$reached[$i];
            my $value = $context eq 'scalar' ? $return->scalar_value // $return->value : $return->value;
            $is = $is->join( $return->valueless && $context eq 'list' || !$value ? $self->_nothing($context) : $self->_value_in( $value, $context, {} ) );
        }
        return $is;
    }
    # _nothing($context) -> what a sub gives that returns nothing.
    method _nothing ($context) {
        return $UNDEF if $context eq 'scalar';
        my $c = $self->_place('nothing');
        $list[$c] = true;
        $self->_shorter( $c, 0 );
        return Chalk::IR::Analysis::Flow::Type->container($c);
    }
    # _value_in($node, $context, \%seen) -> what an operand of a return gives in it.
    method _value_in ( $node, $context, $seen ) {
        return $self->_ask_node($node) if !( $node isa Chalk::IR::Value ) || $seen->{ $self->_number($node) }++;
        my $op = $node->operation;
        my $is = $NONE;
        if ( $op eq 'Phi' ) {
            my @ways = $node->region->inputs->@*;
            for my $k ( 0 .. $node->inputs->$#* ) {
                my $way = $ways[$k];
                $self->_ask( $self->_number($way) ) if blessed($way);
                $is = $is->join( $self->_value_in( $node->inputs->[$k], $context, $seen ) ) if !blessed($way) || $self->_goes_on($way);
            }
            return $is;
        }
        if ( $op eq 'TernaryExpr' ) {
            my ( $test, @arm ) = $node->inputs->@*;
            my $asks = $test->operation eq 'Wantarray';
            $self->_ask_node($test);
            my $arms = $asks ? $context eq 'list' ? 1 : 2 : $self->_arms($test);
            for my $k ( 0, 1 ) { $is = $is->join( $self->_in_arm( $node, $k, $self->_value_in( $arm[$k], $context, $seen ) ) ) if $arms & $k + 1 }
            return $is;
        }
        return $self->_given( $node, $context ) if $op eq 'Call' && $node->is_sub_call && $self->_is_as_called($node);
        return $self->_value_in( $node->inputs->[0], $context, $seen ) if $op eq 'Coerce' && $context eq 'scalar' && $self->_ask_node( $node->inputs->[0] )->may_be( 'several', 'container' );
        $is = $self->_ask_node($node);
        return $is if $context eq 'list' || !$is->may_be( 'several', 'container' );
        # (a list gives its last value, and an array its count)
        if ( $op eq 'ArrayLiteral' && $self->_is_aggregate($node) && !defined $node->symbol ) {
            my $last = $node->inputs->[-1] // return $UNDEF;
            return $self->_value_in( $last, $context, $seen );
        }
        return $is->may_be('several') ? $SCALAR : $is->single->join($INT);
    }

    method _new_object ($node) {
        $self->_give( $self->_variable($node) + $BLESSED, $STR->naming( $self->_class_place( $node->class_name ) // () ) );
        return Chalk::IR::Analysis::Flow::Type->ref_to( 'Object', $self->_variable($node) );
    }

    # _copy($from, \@to, $value, $sub): the elements of an array or hash, by their keys, into others.
    method _copy ( $from, $to, $value, $sub ) {
        for my $t ( $to->@* ) {
            if ( $from->leads_anywhere || grep { ( $is_hash[$_] // false ) != ( $is_hash[$t] // false ) } $from->places ) {
                $self->_fill( [$t], $self->_each($value), $sub );
                next;
            }
            for my $c ( $from->places ) {
                # (what it had the last time was copied then)
                my $how  = "$c $t " . ( $sub // '' ) . ( $self->_is_shifted($c) ? ' shifted' : '' ) . ( defined $sub && $self->_is_so( $self->_sub_item($sub) ) ? ' any time' : '' );
                my $last = $copied{$how} // 0;
                $copied{$how} = $self->_watch($c);
                next if $copied{$how} == $last;
                my @all = grep { $grew[$_] > $last } ( $elements[$c] // [] )->@*;
                for my $e (@all) {
                    my $p = !$some[$e] ? $self->_element( $t, $key[$e] ) : $self->_rest( $t, $self->_is_shifted($c) ? 0 : $from[$e] );
                    $self->_put( $p, $type[$e], $sub );
                }
                $self->_give( $t + $SHIFTS, $INT ) if $self->_is_shifted($c);
            }
        }
        return;
    }

    # --- NAMES, REFERENCES AND WHAT THEY LEAD TO -----------------------------------

    method _name ($node) {
        my $op    = $node->operation;
        # (a field that is an array or a hash has a reference to it)
        return $self->_read($node)->as_container if $self->_is_whole_field($node);
        my $sigil = $op eq 'FieldAccess' ? '$' : $node->sigil;
        return Chalk::IR::Analysis::Flow::Type->container( $self->_variable($node) )->join( $self->_ask( $self->_variable($node) + $STANDS ) ) if $sigil eq '@' || $sigil eq '%';
        return $self->_widest($node) if $sigil ne '$';
        return $self->_read($node)   if $node->mem_in;
        # (it has the one value: a list assignment's, another one each turn if what is assigned is)
        my $p = $self->_variable($node);
        $found = 'n' . ( $recorded{$p} // $self->_number($node) ) . " v$p";
        # (one that no store of the graph names, as `$self`, was given its value elsewhere)
        return $SCALAR unless $stored{$p};
        my $is = $NONE;
        for my $q ( $self->_places_of($node) ) { $is = $is->join( $self->_has($q) )->join( $self->_any_time($q) ) }
        return $is;
    }
    method _element_read ($node) {
        my $of = $self->_ask_node( $node->inputs->[0] );
        if ( $of->leads_anywhere || !$of->may_be( 'Glob', 'GlobRef' ) ) {
            my $is = $self->_read($node);
            # (undef has no element: that is undef, whether or not perl makes it a container)
            return $node->operation eq 'Subscript' && !$of->may_be('several') && $of->may_be('Undef') ? $is->join($UNDEF) : $is;
        }
        # (a glob's slots are what its name has: a sub of any name, too)
        $self->_code($_) for grep { $_ ne $PERLS } $self->_named_subs->@*;
        return $SCALAR;
    }
    method _dereferenced ($node) {
        my $sigil = $node->sigil;
        if ( $sigil eq '$' ) {
            my $is = $self->_read($node);
            # (without strict refs what undef leads to is undef)
            return !$node->strict && defined $node->line && $self->_ask_node( $node->inputs->[0] )->may_be('Undef') ? $is->join($UNDEF) : $is;
        }
        return $self->_widest($node) if $sigil ne '@' && $sigil ne '%';
        my $of = $self->_ask_node( $node->inputs->[0] );
        return $SCALAR->as_container if $overloads && $of->may_be('Blessed[Ref]');
        my $is = $of->as_container;
        # (without strict refs undef has nothing in it; with it, that dies)
        if ( !$node->strict && defined $node->line && $of->may_be('Undef') ) {
            my $empty = $self->_place( $sigil eq '%' ? '(no hash)' : '(no array)' );
            if ( $sigil eq '%' ) { $is_hash[$empty] = true }
            else                 { $list[$empty] = true }
            $self->_shorter( $empty, 0 );
            $is = $is->join( Chalk::IR::Analysis::Flow::Type->container($empty) );
        }
        $is = $is->join( Chalk::IR::Analysis::Flow::Type->container( $self->_by_text($node) ) );
        return $is;
    }

    # _to($place) -> a reference to it, of an object where one was blessed.
    method _to ( $p, $kind ) {
        my $is = Chalk::IR::Analysis::Flow::Type->ref_to( $kind, $p );
        return $self->_ask( $p + $BLESSED )->is_none && $self->_ask( $unknown + $BLESSED )->is_none ? $is : $is->join( $is->as_object );
    }
    # _is_written_list($node) -> is it `(...)`, or a choice of which an arm is one? A reference to it is one to each item.
    method _is_written_list ($node) {
        my $op = $node->operation;
        return !defined $node->symbol && $node->stamp && $node->stamp->is('Array') if $op eq 'ArrayLiteral';
        return $op eq 'TernaryExpr' && grep { $self->_is_written_list($_) } $node->inputs->@[ 1, 2 ];
    }
    method _reference ($node) {
        my $of = $node->inputs->[0];
        return $LIST   if $node->each;
        return $SCALAR if !blessed($of) || !( $of isa Chalk::IR::Value );
        return $LIST if $self->_is_written_list($of);
        my $op = $of->operation;
        if ( $self->_is_place($of) ) {
            return $self->_ask_node($of)->is_none ? $NONE : $SCALAR if defined $node->lvalue;
            my $is = $NONE;
            # (perl calls one to what holds a glob a GLOB, for as long as it does)
            for my $p ( $self->_places_of($of) ) {
                if ( $p == $unknown ) { $is = $is->join( Chalk::IR::Analysis::Flow::Type->named(qw(ScalarRef GlobRef)) ); next }
                $is = $is->join( $self->_to( $p, 'ScalarRef' ) );
                $is = $is->join( $self->_to( $p, 'GlobRef' ) ) if $self->_has($p)->may_be('Glob');
            }
            return $is;
        }
        # (a sub by its name)
        return $self->_code( $of->value ) if $op eq 'Constant' && $of->stamp && $of->stamp->is('Code');
        my $has = $self->_ask_node($of);
        return $NONE if $has->is_none;
        if ( $has->may_be('container') ) {
            # (T1 knows which of the two it is, wherever it is)
            my @kinds = $of->stamp_is('Hash') ? ('HashRef') : $of->stamp_is('Array') ? ('ArrayRef') : qw(ArrayRef HashRef);
            return Chalk::IR::Analysis::Flow::Type->named(@kinds) if $has->leads_anywhere;
            my $is = $NONE;
            $is = $is->join( $self->_to( $_, $is_hash[$_] ? 'HashRef' : 'ArrayRef' ) ) for $has->places;
            return $is;
        }
        return $SCALAR if $op eq 'EntryDef' || $has->may_be('several') || defined $node->lvalue;
        my $p = $self->_variable($node);
        $self->_give( $p, $has );
        my $is = $has->may_be('Glob') ? $self->_to( $p, 'GlobRef' ) : $NONE;
        return $GLOB->holds($has) ? $is : $is->join( $self->_to( $p, 'ScalarRef' ) );
    }

    # _hands_on($node) -> is it a list, as a loop has one, whose items are the variables themselves?
    method _hands_on ($node) {
        return true if $node->operation eq 'AliasList';
        return $node->operation eq 'ArrayLiteral' && !defined $node->symbol && $self->_is_aggregate($node);
    }

    # What an array or a hash is made of: a reference to it, or itself where it is a `my`'s or a list.
    method _made ($node) {
        my $c     = $self->_variable($node);
        my $hash  = $node->operation eq 'HashLiteral';
        my $itself = $self->_is_aggregate($node);
        $is_hash[$c] = $hash;
        if ( !$hash ) {
            # (the values of a list are the variables themselves, for a loop over it to write)
            $list[$c] = true if $self->_hands_on($node);
            my $laid = $self->_laid( $node->inputs, $node ) // return $NONE;
            $self->_lay( $c, $laid, lends => $list[$c] );
            return $itself ? Chalk::IR::Analysis::Flow::Type->container($c) : $self->_to( $c, 'ArrayRef' );
        }
        my $laid = $self->_laid( $node->inputs, $node ) // return $NONE;
        my $keys = $self->_pair( $c, $laid, 0, undef );
        $self->_gives_only( $c, $keys ) if $keys;
        return $itself ? Chalk::IR::Analysis::Flow::Type->container($c) : $self->_to( $c, 'HashRef' );
    }
    # _gives_only($hash, \%keys): a call gives these for sure, and may lack every other.
    method _gives_only ( $c, $keys ) {
        my $sure = $surely{$c} //= { map { ( $_ => true ) } keys $keys->%* };
        delete $sure->@{ grep { !exists $keys->{$_} } keys $sure->%* };
        for my $key ( sort keys( ( $lacked{$c} // {} )->%* ) ) { $self->_give( $lacked{$c}{$key}, $INT ) if !$sure->{$key} }
        return;
    }
    # _lacks($hash, $key) -> may a call not give it?
    method _lacks ( $c, $key ) {
        my $item = $lacked{$c}{$key} //= $self->_new_item;
        $self->_give( $item, $INT ) if $surely{$c} && !$surely{$c}{$key};
        return $self->_is_so($item);
    }

    # _pair($hash, $laid, $first, $sub): the values of a list from an index on are its keys and their values.
    # Gives { the keys it has for sure }, or undef while there is no answer.
    method _pair ( $c, $laid, $first, $sub ) {
        my @parts = $laid->{parts}->@*;
        my $even  = true;
        for ( 1 .. $first ) { $even = false if !@parts || shift(@parts)->{many} }
        @parts = $laid->{parts}->@* if !$even;
        my ( $key, %last );
        for my $part (@parts) {
            my ( $in, $is ) = $part->@{qw(node is)};
            if ( $part->{many} ) {
                # (a hash in a list gives its keys and values in pairs: the values are elements of the new one)
                my @of = $even && !defined $key ? $self->_hashes_in( $part, $first ) : ();
                my $known = @of || !$even ? undef : $self->_part_list($part);
                return if $known && $known->is_none;
                if ( $known && $known->is_exact ) {
                    # (what a call gives has its positions, and names no key)
                    for my $is ( $known->at->@* ) {
                        if    ( !defined $key )        { $key = 'n'; next }
                        elsif ( $key =~ /\Ak(.*)\z/s ) { $last{$1} = $is }
                        else                           { $self->_put( $self->_element( $c, undef ), $is, $sub ) }
                        $key = undef;
                    }
                    next;
                }
                if   (@of) { $self->_copy( Chalk::IR::Analysis::Flow::Type->container($_), [$c], $in, $sub ) for @of }
                else       { $even = false; $self->_put( $self->_element( $c, undef ), $self->_each($in), $sub ) }
                $key = undef;
                next;
            }
            if ( $even && !defined $key ) {
                $key = $in->operation eq 'Constant' && !( $uncertain && $uncertain == $in ) ? 'k' . ( $in->value // '' ) : 'n';
                next;
            }
            # (of two values under one name the last stays)
            if ( $even && $key =~ /\Ak(.*)\z/s ) { $last{$1} = $is }
            else                                { $self->_put( $self->_element( $c, undef ), $is, $sub ) }
            $key = undef;
        }
        if ( $even && defined $key ) {
            if ( $key =~ /\Ak(.*)\z/s ) { $last{$1} = $UNDEF }
            else                        { $self->_put( $self->_element( $c, undef ), $UNDEF, $sub ) }
        }
        $self->_put( $self->_element( $c, $_ ), $last{$_}, $sub ) for sort keys %last;
        return \%last;
    }
    # _hashes_in($part, $first) -> the hashes that it is, all of them, or none; @_ is one from where a sub takes it as that.
    method _hashes_in ( $part, $first ) {
        my $is = $part->{is};
        return () if $is->may_be('several') || $is->leads_anywhere || !$is->single->is_none;
        if ( $part->{node}->operation eq 'ArgsSource' ) {
            my $sub = $home[ $self->_number( $part->{node} ) ];
            my $n   = $part->{gone} // return ();
            $n += $first if $part->{at} < $first;
            return $pairs_from{$sub}{$n} ? $self->_named( $sub, $n ) : ();
        }
        return ( grep { !$is_hash[$_] } $is->places ) ? () : $is->places;
    }
    method _collected ($node) {
        my ( $list, @more ) = $node->inputs->@*;
        my $of = $self->_container($list);
        for my $c ( grep { $_ != $unknown } $self->_containers($of) ) {
            my $p = $self->_element( $c, undef );
            for my $given (@more) {
                $self->_put( $p, $self->_each($given), undef );
                # (`grep`, and a `map` that gives $_ back, give the variables themselves)
                $self->_stand_for_each( $p, $given );
            }
        }
        return $of;
    }
    method _sub_made ($node) { return $self->_code( $node->name ) }
    method _code ($name) {
        my $p = $self->_place("code $name");
        $code_at{$p} = $graphs->{$name} || $name eq $PERLS ? $name : $NOT_READ;
        my $is = $self->_to( $p, 'CodeRef' );
        $self->_give( $any_code, $is );
        return $is;
    }

    # What an assignment gives: the value of the one it wrote.
    method _assigned ($node) {
        return $self->_widest($node) if defined $node->targets || $self->_is_whole_target( $node->inputs->[0] );
        $found = $self->_source( $node->inputs->[1] );
        my $is = $self->_input( $node, 1 );
        return $is->may_be('several') ? $SCALAR : $is;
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
        $unknown  = $self->_place('any');
        $any_code = $self->_new_item;
        $writes{$NOT_READ}{$unknown} = 1;
        for my $name ( sort keys $graphs->%* ) { push $methods{ $name =~ s/.*:://sr }->@*, $name }
        for my $name ( sort { $a cmp $b } ( map { $_->mop ? map { $_->name } $_->mop->classes : () } ( values $graphs->%* )[0] // () ), map { /\A(.*)::/s ? $1 : () } keys $graphs->%* ) {
            $class_at{ $self->_place("class $name") } = $name;
            $any_class = true if $name =~ /\A[-0-9]/;
        }
        my ($program) = values $graphs->%*;
        for my $class ( $program && $program->mop ? $program->mop->classes : () ) {
            my $above = $class->fields_above;
            for my $field ( $class->fields ) { $whole_field{ $class->name . ' ' . ( $above + $field->fieldix ) } = true if $field->sigil ne '$' }
        }
        $any_class = true if grep { $_->operation eq 'EntryDef' && $_->sigil eq '@' && $_->symbol =~ /(?:\A|::)ISA\z/ && !$self->_knows_parents( $_->package ) } @nodes;
        for my $i ( 0 .. $#nodes ) {
            my $node = $nodes[$i];
            my $op   = $node->operation;
            # (an object's class need not be a package that the program has)
            if ( $blesses && $op eq 'Constant' && ( $node->const_type // 'string' ) eq 'string' && $node->value =~ /\A(?!main::|::)[^-0-9]/ ) {
                $class_at{ $self->_place( 'class ' . $node->value ) } = $node->value;
            }
            if ( $op eq 'LexicalAccess' ) {
                my $p = $self->_variable($node);
                $located{ $node->sigil eq '$' ? "$home[$i] " . $node->name : $node->name } = $p if $node->sigil ne '$' ? $node->shared : $node->is_location;
                $is_hash[$p] = true if $node->sigil eq '%';
                $private{$p} = true if $node->sigil eq '@' && !$node->shared;
                # (B::SoN's own mark that a `state` variable has its value: undef until then)
                $self->_put( $p, $UNDEF, undef ) if $node->shared && $node->symbol =~ /\Aonce__state_/;
            }
            elsif ( $op eq 'LocalAlias' ) { $renamed{ $self->_place( 'our $main::' . $node->name ) } = true }
            elsif ( $op eq 'EntryWrite' && $node->binds ) { $renamed{ $self->_variable( $node->inputs->[0] ) } = true }
            elsif ( $op eq 'EntryDef' ) {
                my $p = $self->_variable($node);
                $is_hash[$p] = true if $node->sigil eq '%';
                push $packaged{ $node->sigil }->@*, $p if !defined $own[$p];
                # (a package's symbol table is its globs)
                $self->_put( $self->_element( $p, undef ), $SCALAR, undef ) if $node->symbol =~ /::\z/;
                push $assigned{ $node->symbol =~ s/.*:://sr }->@*, $p if $node->sigil eq '&' && !defined $own[$p];
                # (a name that is no word is perl's; `$_`, `$a` and `$b` are a program's)
                $own[$p] = $node->is_perls_own || $node->symbol =~ /\A[^A-Za-z_]/;
                my $filled = Chalk::Grammar::Perl::TypeLibrary::filled( $node->name ) // ( $own[$p] ? ['Scalar'] : undef );
                my $has    = $filled ? Chalk::IR::Analysis::Flow::Type->named( $filled->@* ) : $node->sigil eq '$' ? $UNDEF : next;
                $self->_put( $node->sigil eq '$' ? $p : $self->_element( $p, undef ), $has, undef );
            }
            elsif ( $self->_is_env($node) ) {
                my $env = $self->_place('our %main::ENV');
                $own[$env] = $is_hash[$env] = true;
                $self->_put( $self->_element( $env, undef ), $self->_env($node)->if_defined, undef );
            }
            elsif ( $op eq 'PostfixDeref' && defined $node->line && !$node->strict ) {
                my $other = $self->_place( 'our ' . $node->sigil );
                $is_hash[$other] = true if $node->sigil eq '%';
                $self->_put( $node->sigil eq '$' ? $other : $self->_element( $other, undef ), $SCALAR, undef );
            }
            elsif ( $op eq 'RegexMatch' || $op eq 'RegexSubst' || $op eq 'Match' || $op eq 'NotMatch' ) {
                my $groups = $self->_groups($node);
                $most_groups = !$groups || !defined $most_groups ? undef : $groups->@* > $most_groups ? scalar( $groups->@* ) : $most_groups;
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
                $targeted{ $self->_number($target) }++;
                $recorded{ $self->_variable($target) } = $self->_number($node) if !blessed( $node->mem_in ) && $target->operation eq 'LexicalAccess';
                $stored{ $self->_variable($target) } = true if $target->operation eq 'LexicalAccess' || $target->operation eq 'EntryDef' || $target->operation eq 'FieldAccess';
            }
        }
        # (`\my $x` has no store on the wire: what it holds until it has one is undef)
        my %first;
        for my $i ( grep { $nodes[$_]->operation eq 'LexicalAccess' && $nodes[$_]->sigil eq '$' && !$targeted{$_} && $nodes[$_]->name ne '$self' } 0 .. $#nodes ) {
            my $p = $self->_variable( $nodes[$i] );
            next if $stored{$p} && $nodes[$i]->shared && $nodes[$i]->symbol =~ /__state_/;
            push $first{$p}->@*, $nodes[$i];
        }
        for my $p ( sort { $a <=> $b } keys %first ) { $self->_put( $p, $UNDEF, undef ) if $self->_is_there_unset( $p, $first{$p} ) }
        # (a sub that reads a variable of another one is noted as if it wrote an item of it, that no write has)
        my %outer;
        for my $i ( 0 .. $#nodes ) {
            my $node = $nodes[$i];
            if ( $node->operation eq 'LexicalAccess' && $node->sigil eq '$' && $node->shared ) { $outer{ $self->_variable($node) }{ $home[$i] } = true }
        }
        for my $node ( grep { $_->operation eq 'Assign' } @nodes ) {
            for my $target ( grep { $_->operation eq 'LexicalAccess' } $node->inputs->@[ 0 .. ( $node->targets // 1 ) - 1 ] ) {
                my $p    = $self->_variable($target);
                my $home = $home[ $self->_number($node) ];
                next if !$outer{$p};
                my @by = grep { $_ ne $home } sort keys $outer{$p}->%*;
                $self->_writes( $_, $p + $STANDS ) for @by;
                $self->_job( '_early', $p, $node ) if @by;
            }
        }
        for my $i ( grep { $nodes[$_]->operation eq 'FieldAccess' } 0 .. $#nodes ) { $self->_writes( $home[$i], $self->_variable( $nodes[$i] ) + $STANDS ) }
        for my $i ( grep { $nodes[$_]->operation eq 'FieldInit' } 0 .. $#nodes ) {
            $sets_fields{ $home[$i] } = true;
            $self->_job( '_early_field', $self->_variable( $nodes[$i] ), $nodes[$i] );
        }
        my %makes_object = map { ( $home[$_] => true ) } grep { $nodes[$_]->operation eq 'NewObject' } 0 .. $#nodes;
        # (one that no store names, as `$self`, is what a method is called on)
        for my $i ( grep { $nodes[$_]->operation eq 'LexicalAccess' && $nodes[$_]->name eq '$self' && !$nodes[$_]->shared } 0 .. $#nodes ) {
            my $p = $self->_variable( $nodes[$i] );
            next if $stored{$p};
            $takes_self{ $home[$i] } = true;
        }
        for my $class ( map { $_->mop ? $_->mop->classes : () } ( values $graphs->%* )[0] // () ) {
            next if !$class->is_class;
            for my $method ( $class->methods ) { $takes_self{ $graph_name{ refaddr( $method->graph ) } // next } = true if $method->graph }
        }
        $stored{ $self->_place("my $_ \$self") } = true for sort keys %takes_self;
        for my $i ( 0 .. $#nodes ) {
            my $node = $nodes[$i];
            my $op   = $node->operation;
            if ( $op eq 'Parameter' && $node->sigil eq '%' ) { $pairs_from{ $home[$i] }{ $node->index } = true }
            next unless $op eq 'HashLiteral' || $op eq 'Assign' && defined $node->targets;
            my @in    = $node->inputs->@*;
            my $first = 0;
            if ( $op eq 'Assign' ) {
                my @to = splice @in, 0, $node->targets;
                $first++ while $first < @to && !$self->_is_whole_target( $to[$first] );
                next if $first == @to || !$to[$first]->can('sigil') || ( $to[$first]->sigil // '' ) ne '%' || @in != 1 || grep { $_->operation eq 'Slice' } @to;
            }
            next unless grep { $_->operation eq 'ArgsSource' } @in;
            my $gone = $self->_gone_at($node) // next;
            $pairs_from{ $home[$i] }{ $gone + $first } = true;
            $passed_as{ $self->_variable( $node->inputs->[$first] ) } = $self->_named( $home[$i], $gone + $first ) if $op eq 'Assign' && $makes_object{ $home[$i] };
        }
        $self->_open if !$whole;
        # (the text of a string eval may do anything, and call any sub)
        if ( grep { $_->operation eq 'Coerce' && $_->stamp && $_->stamp->is('Code') } @nodes ) {
            $self->_give( $unknown + $ALWAYS, $SCALAR );
            $self->_open;
        }
        for my $node ( grep { $_->operation eq 'FieldInit' || $_->operation eq 'EntryDef' } @nodes ) { $stored{ $self->_variable($node) } = true }
        # shortcut: what an overloaded operator or a tie runs may run at any time; stage 6 finds where.
        my @any = ( 'DESTROY', $blesses ? 'AUTOLOAD' : () );
        # (a name all in capitals is one that perl calls, as those of a tie are)
        $self->_job( '_tie_calls', $_ ) for $ties ? grep { my $name = $_; $name =~ /\A[A-Z][A-Z0-9_]+\z/ && !grep { $_ eq $name } @any } sort keys %methods : ();
        my %handles = map { ( $_ => true ) } grep { defined $place{'our %main::SIG'} && ( $graphs->{$_} || $graphs->{"main::$_"} ) } map { $_->value // '' } grep { $_->operation eq 'Constant' } @nodes;
        $self->_job('_handlers') if defined $place{'our %main::SIG'};
        for my $key ( sort keys %overloading ) { $self->_job( '_overload_calls', $key ) }
        for my $name ( ( map { $graphs->{$_} ? $_ : "main::$_" } sort keys %handles ), map { ( $methods{$_} // [] )->@* } @any ) {
            $self->_give( $self->_sub_item($name), $INT );
            $self->_from_outside( $name, $SCALAR );
        }
        return;
    }

    # _overload_calls($key): the subs that classes overload that operator with, which perl calls with the object, the other
    # operand, and whether they were swapped: undef and false for a conversion.
    method _overload_calls ($key) {
        my ( $object, $other ) = ( $NONE, $NONE );
        for my $node (@nodes) {
            my $op = $node->operation;
            if ( $op eq 'NewObject' || $op eq 'Call' && $node->blesses ) { $object = $object->join( $self->_ask_node($node) ) }
            next if $op ne 'Call' || ( $node->builtin_kind // '' ) ne 'overloaded_op' || $node->inputs->[0]->value ne $key;
            my ( $left, $right ) = ( $self->_ask_node( $node->inputs->[1] ), $self->_ask_node( $node->inputs->[2] ) );
            $other = $other->join($right) if $left->may_be('Blessed[Ref]');
            $other = $other->join($left)  if $right->may_be('Blessed[Ref]');
        }
        my $converts = Chalk::Grammar::Perl::TypeLibrary::converts($key);
        for my $sub ( $self->_overload_subs($key)->@* ) {
            $self->_give( $self->_sub_item($sub), $INT );
            if ( !$whole ) { $self->_from_outside( $sub, $SCALAR ); next }
            next if $object->is_none;
            $self->_give( $self->_context( $sub, 'scalar' ), $INT );
            my $args = $self->_args($sub);
            $self->_put( $self->_element( $args, 0 ), $object, undef );
            $self->_put( $self->_place("my $sub \$self"), $object, undef ) if $takes_self{$sub};
            # (perl makes -$x of 0 - $x, and $x++ of $x + 1)
            $self->_put( $self->_element( $args, 1 ), $converts ? $UNDEF : $other->join($INT), undef );
            $self->_put( $self->_element( $args, 2 ), $converts ? $FALSE : $UNDEF->join($FALSE)->join($TRUE), undef );
            $self->_shorter( $args, 3 );
        }
        return $NONE;
    }
    method _overload_subs ($key) {
        my %sub;
        my ($any) = values $graphs->%*;
        my $mop   = $any->mop // return [];
        for my $class ( $mop->classes ) {
            my $method = $self->_overloads( $class->name, $key ) // next;
            my $sub    = $self->_find( $class->name, $method ) // next;
            $sub{$sub} = true if $sub ne $NOT_READ;
        }
        return [ sort keys %sub ];
    }

    # _tie_calls($name): the methods of that name, which perl calls of a variable or a handle that is tied, at any time.
    method _tie_calls ($name) {
        my $object = $self->_tie_object;
        for my $sub ( $methods{$name}->@* ) {
            $self->_give( $self->_sub_item($sub), $INT );
            if ( !$whole ) { $self->_from_outside( $sub, $SCALAR ); next }
            $self->_give( $self->_context( $sub, $_ ), $INT ) for qw(list scalar void);
            my $makes = $name =~ /\ATIE/;
            # (what makes the object is given what tie is, from the class on; what prints, the object and what is printed)
            my @by = $makes ? grep { $_->operation eq 'Call' && $_->is_tie_builtin } @nodes : $name eq 'PRINT' ? grep { $_->operation eq 'Print' } @nodes : ();
            for my $call (@by) {
                my @in = $call->inputs->@*;
                shift @in if $makes || $call->has_filehandle;
                # (the text that print makes of a value is made after the method was called)
                @in = map { $_->operation eq 'Coerce' ? $_->inputs->[0] : $_ } @in if !$makes;
                my $laid = $self->_laid( \@in, $call ) // next;
                $self->_lay( $self->_args($sub), $laid, from => $makes ? 0 : -1, lends => true, both => true );
            }
            next if $makes || $object->is_none;
            $self->_put( $self->_element( $self->_args($sub), 0 ), $object, undef );
            $self->_put( $self->_place("my $sub \$self"), $object, undef ) if $takes_self{$sub};
            next if @by;
            $self->_put( $self->_rest( $self->_args($sub), 1 ), $SCALAR, undef );
            $self->_shorter( $self->_args($sub), 1 );
            for my $n ( sort keys( ( $pairs_from{$sub} // {} )->%* ) ) {
                $self->_put( $self->_element( $self->_named( $sub, $n ), undef ), $SCALAR, undef );
                $self->_gives_only( $self->_named( $sub, $n ), {} );
            }
        }
        return $NONE;
    }
    # _tie_object() -> the object behind a variable that is tied: what a method that makes one gives.
    method _tie_object () {
        my $is = $NONE;
        $is = $is->join( $self->_of_tie($_) ) for grep { /\ATIE/ } sort keys %methods;
        return $whole ? $is : $SCALAR;
    }
    # _of_tie($name) -> what perl's calls of the methods of that name give; of one the program does not have, anything.
    method _of_tie ($name) {
        return $SCALAR if !$whole || !$methods{$name} || $methods{AUTOLOAD} || $assigned{$name};
        my $is = $NONE;
        $is = $is->join( $self->_result_of( $_, 'scalar' ) ) for $methods{$name}->@*;
        return $is;
    }

    # _handlers: what %SIG has may run at any time. The one of a warning is given what a builtin of its name is, or
    # text; the one of a death anything; and that of a signal its name.
    method _handlers () {
        my $sig = $place{'our %main::SIG'};
        my $any = $self->_contents( Chalk::IR::Analysis::Flow::Type->container($sig) );
        if ( $any->leads_anywhere ) {
            for my $sub ( sort keys $graphs->%* ) {
                $self->_give( $self->_sub_item($sub), $INT );
                $self->_from_outside( $sub, $SCALAR );
            }
            return $NONE;
        }
        for my $sub ( sort map { $code_at{$_} // () } $any->places ) {
            $self->_give( $self->_sub_item($sub), $INT );
            next if $sub eq $NOT_READ;
            $self->_put( $self->_element( $self->_args($sub), 0 ), $STR, undef );
            $self->_shorter( $self->_args($sub), 1 );
            $self->_give( $self->_context( $sub, $_ ), $INT ) for qw(list scalar void);
        }
        for my $of ( $any->places ) {
            my $sub = $code_at{$of} // next;
            next if $sub eq $NOT_READ;
            if ( grep { $_ == $of } $self->_has( $self->_element( $sig, '__DIE__' ) )->places ) { $self->_put( $self->_element( $self->_args($sub), 0 ), $SCALAR, undef ) }
            next if !grep { $_ == $of } $self->_has( $self->_element( $sig, '__WARN__' ) )->places;
            for my $call ( grep { $_->operation eq 'Call' && $_->is_builtin && '__' . uc( $_->name ) . '__' eq '__WARN__' && $_->inputs->@* } @nodes ) {
                $self->_put( $self->_element( $self->_args($sub), 0 ), $self->_each( $call->inputs->[0] ), undef );
            }
        }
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
        while ( @todo || %doubts ) {
            if ( !@todo ) {
                my @two = map { $doubts{$_} } sort keys %doubts;
                %doubts = ();
                $self->_give( $_, $INT ) for @two;
                next;
            }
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
        $self->_write($node) if $WRITES{ $node->operation } || $self->_blocks($node)->@*;
        return $self->_grow( $i, sub () { $self->_rule($node) } ) || $added;
    }
    # _work($i) -> the same of an item that is no node.
    method _work ($i) {
        my ( $rule, @of ) = $job[$i]->@*;
        return $self->_grow( $i, sub () { $self->$rule(@of) } );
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
    method _never_returns ($node) { return $node->operation eq 'Call' && $self->_ask_node($node)->is_none }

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
        # (a sub may leave a block of its caller, by `last`, and never come back)
        return $self->_on($before) ? 1 : 0 if $op eq 'Leave' && $before && $before->operation eq 'Call';
        return !$before || $self->_goes_on($before) ? 1 : 0;
    }

    # _arms($test) -> 1 where its value may be true, 2 where it may be false, 3 for both.
    method _arms ($test) {
        # (a test of an effect, as a list assign's: how many it assigned)
        return $self->_on($test) ? 3 : 0 unless $test isa Chalk::IR::Value;
        my $type = $self->_ask_node($test);
        return $self->_arms_of_count($test) if $self->_counts_args($test);
        if ( $test->operation eq 'Count' && !( $uncertain && $uncertain == $test ) ) {
            my $of = $self->_ask_node( $test->inputs->[0] );
            return 0 if $of->is_none;
            return 3 if !$of->may_be('container');
            my $list = $self->_listed( [ $test->inputs->[0] ], $test );
            return 0 if $list->is_none;
            return ( $list->has(0)->is_none ? 0 : 1 ) + ( $list->may_lack(0) ? 2 : 0 ) if $list->is_known;
        }
        return 1 * !$type->if_true->is_none + 2 * !$type->if_false->is_none unless $test->operation eq 'Constant' && !( $uncertain && $uncertain == $test );
        return 0 if $type->is_none;
        return $test->value ? 1 : 2;
    }

    # _counts_args($test) -> is it `@_ > N`, which asks if a parameter was given?
    method _counts_args ($test) {
        return false if $test->operation ne 'NumGt';
        my ( $count, $n ) = $test->inputs->@*;
        return false if $uncertain && ( $uncertain == $n || $uncertain == $count || $uncertain == $test );
        return $count->operation eq 'Count' && $count->inputs->[0]->operation eq 'ArgsSource' && $n->operation eq 'Constant' && $n->value =~ /\A[0-9]+\z/;
    }
    # _arms_of_count($test) -> its ways out, by how many arguments the calls pass.
    method _arms_of_count ($test) {
        my ( $count, $n ) = $test->inputs->@*;
        my $gone = $self->_gone_at($count) // return 3;
        my $at   = $n->value + $gone;
        my $args = $self->_args( $home[ $self->_number($test) ] );
        $self->_ask($args);
        my $some = grep { $some[$_] || $key[$_] >= $at } ( $elements[$args] // [] )->@*;
        return ( $some ? 1 : 0 ) + ( $self->_may_lack( $args, $at ) ? 2 : 0 );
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

    # _gives_one($call) -> is it of a builtin that gives one value in a list, too, by the declarations that take so many
    # operands? (T1 may leave out a block. One of no type may give anything.)
    method _gives_one ($call) {
        return false if !$call->is_builtin;
        my $declared = $self->_declarations($call);
        return defined Chalk::Grammar::Perl::BuiltinTable::fact( $call->name, 'return_type' ) if !$declared;
        for my $d ( $declared->@* ) {
            next if $d->{returns} && !Chalk::IR::Analysis::Flow::Type->declared( $d->{returns} )->may_be('several');
            my $needs = 0;
            for my $param ( ( $d->{params} // [] )->@* ) {
                $needs++ if !defined $param->{default} && !grep { ref $_ ? $_->[0] eq 'Optional' : $_ =~ /\A(?:Code|List)\z/ } $param->{type}->@*;
            }
            return false if $needs <= $call->inputs->@*;
        }
        return true;
    }

    # _may_be_list($node) -> may a value of code that nothing calls be several? One of its parts has to be, in a merge or a
    # choice, and a store is of several into an array, a hash or a list. (%seen: a loop's merge is a part of itself)
    method _may_be_list ( $node, $seen = {} ) {
        return false if $seen->{ refaddr($node) }++ || $self->_widest($node) != $LIST;
        my $op = $node->operation;
        return defined $node->targets || $self->_is_whole_target( $node->inputs->[0] ) if $op eq 'Assign';
        return true if $op !~ /\A(?:Phi|TernaryExpr|And|Or|DefinedOr)\z/;
        my @parts = $op eq 'TernaryExpr' ? ( $node->inputs->[1], $node->inputs->[2] ) : $node->inputs->@*;
        return scalar( grep { blessed($_) && $self->_may_be_list( $_, $seen ) } @parts ) > 0;
    }

    # _widest($node) -> what a value there can be: one, or several where T1 has a list.
    method _widest ($node) {
        # (B::SoN does not say how many a sub gives, though its call does)
        return $SCALAR if $self->_is_place($node) || $node->operation eq 'Call' && ( ( $node->want // '' ) eq 'scalar' || $self->_gives_one($node) );
        my $stamp = $node->stamp;
        return $SCALAR if !$MAY_GIVE_SEVERAL{ $node->operation } && ( !$stamp || $stamp->is('Unknown') );
        return !$stamp || $stamp->is_subtype( Chalk::MOP::Type->named('Scalar') ) ? $SCALAR : $LIST;
    }

    method _input ( $node, $k ) {
        my $in = $node->inputs->[$k];
        return $SCALAR if !blessed($in);
        my $is = $self->_ask_node($in);
        return $is->may_be('container') ? $LIST : $is;
    }

    method _constant ($node) { 
        my $is = Chalk::IR::Analysis::Flow::Type->literal( $node->const_type // 'string', $node->value );
        $is = $STR if !$numerals && ( $node->const_type // 'string' ) eq 'string' && $NUM->holds($is);
        return $is if !$is->names_any_class;
        my $class = $self->_class_place( $node->value );
        # (where something is blessed each text names a class: see _scan)
        return defined $class ? $is->naming($class) : $blesses ? $is : $is->naming;
    }
    # _counted($node): without strict refs, the count of an array through undef is undef.
    method _counted ($node) {
        my $of = $node->inputs->[0];
        my $is = $self->_makes($node);
        return $is if $of->operation ne 'PostfixDeref' || $of->sigil ne '@' || $of->strict || !defined $of->line;
        return $self->_ask_node( $of->inputs->[0] )->may_be('Undef') ? $is->join($UNDEF) : $is;
    }
    method _makes ($node) {
        return $LIST if $self->_is_list($node);
        return $MAKES{ $node->operation };
    }
    # _exists($node): where a class's new asks if a field was given a value, its calls say.
    method _exists ($node) {
        my $any = $MAKES{Defined};
        my ( $of, $by ) = $node->inputs->@*;
        return $any if !$sets_fields{ $home[ $self->_number($node) ] };
        my $key = $self->_key( $node, $by ) // return $any;
        my $is  = $NONE;
        for my $c ( $self->_containers( $self->_container($of) ) ) {
            my $given = $passed_as{$c} // return $any;
            $is = $is->join($TRUE) if !$self->_has( $self->_element( $given, $key ) )->is_none;
            $is = $is->join($FALSE) if $self->_lacks( $given, $key );
        }
        return $is;
    }
    # _deleted($node) -> what the element had. (new takes out only what it saw is there)
    method _deleted ($node) {
        return $LIST if $self->_is_list($node);
        return $SCALAR if $ties;
        my ( $of, $by ) = $node->inputs->@*;
        my $key = $self->_key( $node, $by );
        my $new = $sets_fields{ $home[ $self->_number($node) ] };
        my $is  = $NONE;
        for my $c ( $self->_containers( $self->_container($of) ) ) {
            return $SCALAR if $c == $unknown || $list[$c];
            my $given = $new ? $passed_as{$c} : undef;
            my $from  = $given // $c;
            my $at    = defined $key ? $self->_element( $from, $key ) : undef;
            $is = $is->join( defined $at ? $self->_has($at)->join( $self->_any_time($at) ) : $self->_each_of($from) );
            $is = $is->join($UNDEF) if !defined $given;
        }
        return $is;
    }
    method _is_list ($node) {
        return $self->_widest($node) == $LIST;
    }
    method _defined ($node) {
        my $of = $self->_input( $node, 0 );
        my $is = $of->if_defined->is_none ? $NONE : $TRUE;
        return $of->if_undef->is_none ? $is : $is->join($FALSE);
    }
    method _same ($node)     { return $self->_input( $node, 0 ) }

    # --- MATCHES ---------------------------------------------------------------
    #
    # T1 says which match a group is of, and perl puts groups back at the end of a block, so what is left to know is
    # whether that match matched: a Pi of it says so. Where nothing does, the group may be one of the last that did.

    # _itself($node) -> the value that a Pi is of, or that value.
    sub _itself ($node) {
        $node = $node->inputs->[0] while $node->operation eq 'Pi';
        return $node;
    }
    method _matched ($node) {
        # (the match of an s///e has no text of its own where its code reads its groups)
        return $NONE if $node->inputs->@* && $self->_input( $node, 0 )->is_none;
        return $self->_is_list($node) ? $LIST : $TRUE->join($FALSE);
    }
    # _groups($match) -> [ what each group is after it matched ], or undef where its pattern does not say.
    method _groups ($match) {
        return if $match->operation !~ /\ARegex/ || $match->operation eq 'RegexSubst' && $match->pattern_is_input;
        my $sure = Chalk::Regex::Groups::of_pattern( $match->pattern, $match->flags // '' ) // return;
        return [ map { $_ ? $STR : $STR->join($UNDEF) } $sure->@* ];
    }
    # _list_if_matched($match) -> the list that it gives if it matched: its groups, or 1 where it has none; under /g
    # those of each time, or the text of each.
    method _list_if_matched ($match) {
        my $groups = $self->_groups($match);
        return Chalk::IR::Analysis::Flow::List->of( 0, [], $STR->join($UNDEF) ) if !$groups;
        my $again = ( $match->flags // '' ) =~ /g/;
        $groups = [ $again ? $STR : $INT ] if !$groups->@*;
        my $more = $NONE;
        if ($again) { $more = $more->join($_) for $groups->@* }
        return Chalk::IR::Analysis::Flow::List->of( scalar( $groups->@* ), $groups, $more );
    }
    # _given_by_match($pi) -> what a variable of a list assignment has where the match that gives the list matched.
    method _given_by_match ($pi) {
        my $of      = _itself($pi);
        my @targets = $pi->given->inputs->@*;
        my $match   = _itself( pop @targets );
        for my $k ( 0 .. $#targets ) { return $self->_list_if_matched($match)->value($k) if $targets[$k] == $of }
        return $SCALAR;
    }
    # _group($capture): A GROUP IS A PLACE that a match writes, however deep the calls are. So a call that may run the
    # same match again undoes what a test proved of it.
    method _group ($node) {
        my $of = $node->inputs->[0];
        return $NONE if $self->_ask_node($of)->is_none;
        my $any = $STR->join($UNDEF);
        my $match = _itself($of);
        my $sure = !$match->inputs->@*;
        for ( my $pi = $of ; $pi->operation eq 'Pi' ; $pi = $pi->inputs->[0] ) { $sure = true if $pi->test eq 'true' && $pi->holds }
        if ( !$sure || $ties ) {
            $found = 'n' . $self->_number($node);
            return $whole && defined $most_groups && $node->n > $most_groups ? $UNDEF : $any;
        }
        my $n      = $node->n;
        my $groups = $self->_groups($match);
        my $is     = !$n ? $STR : !$groups ? $any : $n > $groups->@* ? $UNDEF : $groups->[ $n - 1 ];
        $self->_put( $self->_variable($node), $is, $home[ $self->_number($node) ] );
        return $self->_read($node);
    }
    # _substituted($node) -> the text after an s/// or a tr///; where nothing was put in, the value may be as it was.
    method _substituted ($node) {
        my $was = $node->inputs->[0];
        $was = $was->inputs->[0] if $was->operation eq 'Coerce';
        my $is = $self->_ask_node($was);
        return $is if $is->is_none;
        return $is->join($STR) if ( $node->flags // '' ) !~ /r/;
        # (an s///r that finds nothing gives text of what it was given, but undef stays undef; a tr///r gives text)
        return $node->operation eq 'RegexSubst' && $is->may_be('Undef') ? $STR->join($UNDEF) : $STR;
    }

    # _proved($pi) -> what a test left of the value it is of.
    method _proved ($pi) { return $self->_left_by( $pi, $self->_ask_node( $pi->inputs->[0] ) ) }
    # _left_by($pi, $type) -> it, without the members that the test rules out in that arm.
    method _left_by ( $pi, $is ) {
        # (a tied variable is read again after the test)
        return $is if $ties || $is->may_be( 'several', 'container' );
        my $name = $pi->against;
        return $is if $uncertain && $name && $uncertain == $name;
        my $asked = $pi->test;
        return $is if $asked eq 'came by';
        return $self->_given_by_match($pi) if $asked eq 'given';
        if ( $asked =~ /class\z| eq\z|sub\z/ ) { return $self->_left_by_class( $pi, $is, $name->operation eq 'Constant' ? $name->value : undef ) }
        # (an object is false for `ref` and `blessed` where its class is named 0)
        return $is->proved( $asked, $pi->holds, $self->_may_be_odd($is) );
    }
    # _may_be_odd($type) -> may it be an object of a class named 0?
    method _may_be_odd ($is) {
        return true if $any_class || !$whole || $is->leads_anywhere || !$self->_ask( $unknown + $BLESSED )->is_none;
        return !!grep { $self->_ask( $_ + $BLESSED )->names_a_number } $is->places;
    }
    # _left_by_class($pi, $type, $name) -> the same of a test that compares with a name, or asks for one.
    method _left_by_class ( $pi, $is, $name ) {
        return $is if !defined $name;
        my ( $asked, $holds ) = ( $pi->test, $pi->holds );
        if ( $asked eq 'reference eq' || $asked eq 'reftype eq' ) {
            return $is->proved( 'reference', !$holds, $self->_may_be_odd($is) ) if $name eq '' && $asked eq 'reference eq';
            my $kind = Chalk::Grammar::Perl::TypeLibrary::reference_named($name);
            # (what is no SCALAR may be a REF, which is of the same kind)
            return !$holds && $kind eq 'Scalar' ? $is : $is->proved_kind( $kind, $asked eq 'reftype eq', $holds ) if $kind;
            return $holds ? $is->proved( 'reference', true, false ) : $is if $asked eq 'reftype eq' || !defined $self->_class_place($name);
        }
        # (a class may be asked through a method that the program wrote for it)
        my $own = Chalk::Grammar::Perl::TypeLibrary::its_method($asked);
        return $is if defined $own && ( $graphs->{"UNIVERSAL::$own"} || $assigned{$own} );
        my $objects = $self->_objects_that( $is->proved( 'defined blessed', true, false ), $asked, $name, $holds );
        return $objects->join( $is->proved( 'defined blessed', false, false ) ) if !$holds;
        # (a method may be called by the name of a class, and on a handle)
        return $asked =~ /->/ ? $objects->join( $any_class || !$whole ? $is : $is->if_may_name ) : $objects;
    }
    # _objects_that($objects, $asked, $name, $holds) -> those of a class for which the test may hold, or may fail.
    method _objects_that ( $is, $asked, $name, $holds ) {
        return $is if $any_class || !$whole || $is->leads_anywhere || !$self->_ask( $unknown + $BLESSED )->is_none;
        my @kept;
        for my $p ( $is->places ) {
            my $by    = $self->_ask( $p + $BLESSED );
            my $rules = $holds ? 'no' : 'yes';
            # (a class that is called like a number may be below any, but has not another's name)
            my $odd = $by->names_a_number && ( !$holds || $asked ne 'reference eq' || $name =~ /\A[-0-9]/ );
            push @kept, $p if $by->names_any_class || $odd || grep { $self->_is_so_of( $class_at{$_}, $asked, $name ) ne $rules } $by->classes;
        }
        # (what a `class` makes is neither an array nor a hash, and what is blessed is not always known to be one)
        my %kind;
        for my $p (@kept) {
            my $by = $self->_ask( $p + $BLESSED );
            for my $c ( $by->names_a_number ? undef : (), $by->classes ) {
                my $class = defined $c ? $self->_class( $class_at{$c} ) : undef;
                $kind{ $class && $class->is_class ? 'object' : $is_hash[$p] ? 'hash' : 'other' } = true;
            }
        }
        return $is->at_places( [@kept], \%kind );
    }
    # _is_so_of($class, $asked, $name) -> does the test hold for its objects? yes, no or maybe.
    method _is_so_of ( $class, $asked, $name ) {
        $name =~ s/\A(?:main)?::(?=.)//;
        return $class eq $name ? 'yes' : 'no' if $asked eq 'reference eq';
        return 'maybe' if $self->_find( $class, Chalk::Grammar::Perl::TypeLibrary::its_method($asked) );
        if ( $asked eq '->sub' ) {
            my $sub = $self->_find( $class, $name );
            return $sub ne $NOT_READ ? 'yes' : 'maybe' if defined $sub;
            return 'maybe' if $assigned{$name} || Chalk::Grammar::Perl::TypeLibrary::universal($name) || $graphs->{"UNIVERSAL::$name"};
            return $self->_ancestors( $class, sub ($at) { return $self->_has_no_sub( $at, $name ) } ) ? 'no' : 'maybe';
        }
        return 'yes' if $class eq $name;
        return 'maybe' if Chalk::Grammar::Perl::TypeLibrary::may_be_a_reference($name);
        my $is_one = false;
        my $own    = Chalk::Grammar::Perl::TypeLibrary::its_method($asked);
        my $known  = $self->_ancestors( $class, sub ($at) {
            $is_one = true if $at->name eq $name;
            return !defined $self->_find( $at->name, $own );
        } );
        return $is_one ? 'yes' : $known ? 'no' : 'maybe';
    }
    method _knows_parents ($name) {
        my $class = $self->_class( $name // 'main' ) // return false;
        return defined $class->parents;
    }
    # _ancestors($class, $each) -> is $each true of it and of every class above it, and are those all known?
    method _ancestors ( $name, $each ) {
        my ( @next, %seen ) = ($name);
        while ( defined( my $at = shift @next ) ) {
            next if $seen{$at}++;
            my $class = $self->_class($at) // return false;
            return false if !$each->($class);
            my $parents = $class->parents // return false;
            push @next, $parents->@*;
        }
        return true;
    }
    # _has_no_sub($class, $name) -> is it known to have none of that name, in itself?
    method _has_no_sub ( $class, $name ) {
        my @named = ( $class->unloaded, map { $_->name } $class->subs, $class->methods );
        push @named, map { $_->name =~ s/\A\W//r } $class->fields;
        return !grep { $_ eq $name } @named;
    }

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
        my ( $if, @arm ) = $node->inputs->@*;
        my $arms = $self->_arms($if);
        my $all  = $NONE;
        # (of two arrays it is an array: either one)
        for my $k ( 0, 1 ) {
            next if !( $arms & $k + 1 );
            $all = $all->join( $self->_in_arm( $node, $k, $self->_ask_node( $arm[$k] ) ) );
        }
        return $all;
    }
    # _in_arm($choice, $k, $type) -> what that arm is: the condition itself is true in the one, and false in the other.
    method _in_arm ( $node, $k, $is ) {
        my ( $if, @arm ) = $node->inputs->@*;
        return $is if $arm[$k] != $if || $ties || $is->may_be( 'several', 'container' );
        return $k ? $is->if_false : $is->if_true;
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

    # _trimmed($node) -> what chomp or chop leaves: undef as it is.
    method _trimmed ($node) {
        my $of = $self->_input( $node, 0 );
        return $of if $of->is_none || $UNDEF->holds($of);
        return Chalk::Grammar::Perl::TypeLibrary::leaves_text( $node->kind ) ? $of->if_defined->is_none || $of->if_undef->is_none ? $STR : $STR->join($UNDEF) : $of->join($STR);
    }

    method _coerce ($node) {
        my $of = $self->_input( $node, 0 );
        my $to = $node->to_repr;
        return $NONE                                  if $of->is_none;
        # (an object may convert itself to any text, or number; and one whose class overloads the operator that this is
        # an operand of is given to that as it is)
        my $itself = $self->_may_overload($of) ? $OBJECT : $NONE;
        $of = $of->join($STR) if $overloads && $of->may_be('Blessed[Ref]');
        return $of->as_number->join($itself)          if $to eq 'Num';
        return ( $numerals ? $of->as_string : $STR )->join($itself) if $to eq 'Str';
        return $INT                                   if $to eq 'Int';
        # (one value of a list picked from is the last)
        if ( $to eq 'Scalar' && $node->inputs->[0]->operation eq 'Slice' ) {
            my $last = $self->_spread( $node->inputs->[0] )->[-1];
            return $last == $node->inputs->[0] ? $self->_each_listed($last) // $SCALAR : $self->_ask_node($last);
        }
        return $of if $to eq 'Scalar' && !$of->may_be('several');
        return $self->_widest($node);
    }

    # --- OPERATORS AND BUILTINS: CORE.tpm says what each gives ----------------

    method _operator ( $node, $fixity, $op ) {
        my @operands = map { $self->_input( $node, $_ ) } 0 .. $node->inputs->$#*;
        for my $of (@operands) { return $NONE if $of->is_none }
        my $sub_runs = !!grep { $self->_may_overload($_) } @operands;
        # (an object may convert itself to any text, or number)
        if ($overloads) { @operands = map { $_->may_be('Blessed[Ref]') ? $_->join($STR) : $_ } @operands }
        my $is = $self->_operator_itself( $node, $fixity, $op, \@operands );
        return $is if !$sub_runs || $is->may_be('several');
        return $self->_widest($node) if $whole;
        # (an overload that is not seen is taken to give what the operator does, or an object; a comparison may give a count)
        $is = $is->join($INT) if $is->may_be('False');
        $is = $is->join($OBJECT);
        $is = $is->join( $self->_result_of( $_, 'scalar' ) ) for map { $self->_overload_subs($_)->@* } sort keys %overloading;
        return $is;
    }
    # _unconverted($node) -> the value itself, where B::SoN reads it as a number.
    sub _unconverted ($node) {
        $node = $node->inputs->[0] while $node->operation eq 'Coerce';
        return $node;
    }
    method _operator_itself ( $node, $fixity, $op, $of ) {
        my @operands = $of->@*;
        my $declared = Chalk::Grammar::Perl::CoreTable::declared( $op, $fixity );
        if ( !$declared ) {    # (a builtin that is a node of its own, as length is)
            $fixity   = 'named';
            $declared = Chalk::Grammar::Perl::CoreTable::declared($op) // return $self->_widest($node);
        }
        return $LIST if $self->_is_list($node);
        my $gives = Chalk::Grammar::Perl::TypeLibrary::gives( $op, $fixity );
        my $one   = $self->_declared($declared);
        # (`|` and its kin are declared for numbers and for text; without the bitwise feature, perl looks at the operands)
        if ( $node->can('flavor') ) {
            my $flavor = $node->flavor // '';
            return $STR if $flavor eq 'string';
            my $number = $self->_declared( [ grep { $_->{params}[0]{type}[0] ne 'Str' } $declared->@* ] );
            # (one that is surely a number makes it an operation on numbers, but a type of numbers may be of text here)
            return $number if $flavor eq 'numeric' || !$numerals && grep { $NUM->holds( $self->_ask_node( _unconverted($_) ) ) } $node->inputs->@*;
            return $number->join($STR);
        }
        if ( my $apart = $gives->{for} ) {
            my ( $these, $give ) = map { Chalk::IR::Analysis::Flow::Type->named( $_->@* ) } $apart->@*;
            my $of = $operands[0];
            return $NONE->join( $of->may_be( split /\|/, $these->text ) ? $give : $NONE )->join( $these->holds($of) ? $NONE : $one );
        }
        my $takes = $declared->[0]{params} // [];
        return $one unless $takes->@* && !grep { $_->{type} && $_->{type}[0] !~ /\A(?:Num|Int)\z/ && !$gives->%* } $takes->@*;
        return $one unless $gives->%* || $one->may_be('Num') && !$one->may_be('False');
        if ( $node->can('integer') && $node->integer && !$gives->{step} ) {
            return $gives->{keeps_text} && $operands[0]->may_be( '(str)', 'DualVar' ) ? $STR : $INT;
        }
        return $self->_arithmetic( $gives, $one, \@operands );
    }

    # _overloaded_op($call) -> what an operator gives that a class overloads, by its key, and its two operands: what the
    # sub does for an object, and a number for anything else, as for an object of a class that has no such sub.
    method _overloaded_op ($node) {
        my ( $key, @operands ) = map { $self->_input( $node, $_ ) } 0 .. 2;
        $key = $node->inputs->[0]->value;
        my @read   = map { $_->may_be('Blessed[Ref]') ? $_->join($STR) : $_ } @operands;
        my $is     = $self->_arithmetic( Chalk::Grammar::Perl::TypeLibrary::gives( $key, 'infix' ), $self->_declared( Chalk::Grammar::Perl::CoreTable::declared( $key, 'infix' ) ), \@read );
        my @object = grep { $_->may_be('Blessed[Ref]') } @operands;
        return $is if !@object;
        # (one operand that is always an object of a class with the sub is enough)
        my $always = false;
        for my $of (@object) {
            my $classes = $self->_classes($of) // next;
            $always = true if $classes->@* && $OBJECT->holds($of) && !grep { !defined $self->_overloads( $class_at{$_}, $key ) } $classes->@*;
        }
        $is = $NONE if $always;
        $is = $is->join( $self->_result_of( $_, 'scalar' ) ) for $self->_overload_subs($key)->@*;
        return $whole ? $is : $is->join($OBJECT);
    }
    # _overloads($class, $key) -> the name of the method that it, or a class above it, does that with; undef for none.
    method _overloads ( $name, $key ) {
        my $class = $self->_class($name) // return;
        for my $at ( $class->order->@* ) {
            return if !defined $at;
            my $method = ( $overloading{$key} // {} )->{$at};
            return $method if defined $method;
        }
        return;
    }
    # _may_overload($type) -> may it be an object whose class overloads an operator itself, and not a conversion alone?
    method _may_overload ($is) {
        return $overloads && $is->may_be('Blessed[Ref]') && ( !$whole || !!grep { !Chalk::Grammar::Perl::TypeLibrary::converts($_) } keys %overloading );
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

    # _may_take_a_tied(\@declared) -> is a handle, an array or a hash among its operands?
    method _may_take_a_tied ($declared) {
        for my $one ( $declared->@* ) {
            my $takes = $one->{params} // next;
            for my $param ( $takes->@* ) {
                for my $type ( $param->{type}->@* ) { return true if !ref $type && $type =~ /\A(?:Glob|FileHandle|Array|Hash)\z/ }
            }
        }
        return false;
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
            # (what gives Inf for Inf gives no NaN for what is finite, though ++ is declared for NaN as well)
            $one = $one->without_nan if $gives->{inf};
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
        for my $k ( 0 .. $node->inputs->$#* ) { return $NONE if $self->_input( $node, $k )->is_none }
        return $self->_widest($node) if !$node->is_sub_call && !$node->is_builtin || $node->xs;
        return $self->_given( $node, $self->_contexts( $node, $home[ $self->_number($node) ] ) ) if $node->is_sub_call;
        return $self->_code( $home[ $self->_number($node) ] ) if $node->is_current_sub;
        return $self->_overloaded_op($node) if ( $node->builtin_kind // '' ) eq 'overloaded_op';
        my $declared = $self->_declarations($node);
        if ( !$declared ) {
            # (one that perl has as an operator, or part of one)
            my $type = Chalk::Grammar::Perl::BuiltinTable::fact( $node->name, 'return_type' ) // return $self->_widest($node);
            my $is   = Chalk::IR::Analysis::Flow::Type->named($type);
            return Chalk::Grammar::Perl::BuiltinTable::fact( $node->name, 'may_be_undef' ) ? $is->join($UNDEF) : $is;
        }
        my $is   = $self->_declared($declared);
        my $tied = $NONE;
        return $self->_input( $node, 0 )->as_object if $node->blesses;
        my $kind = $node->builtin_kind // '';
        return $kind eq 'tied_object' ? $self->_tie_object->join($UNDEF) : $self->_tie_object if $kind eq 'tied_object' || $kind eq 'binds';
        # shortcut: any handle, array or hash may be the tied one, whose method perl gives the result of; ask which if programs that tie need it
        if ( $ties && !$self->_shifts_args($node) && $self->_may_take_a_tied($declared) ) {
            return $LIST if $self->_is_list($node);
            $tied = $self->_of_tie( uc $node->name );
        }
        my $does = Chalk::Grammar::Perl::TypeLibrary::moves( $node->name );
        if ( $does && $does->{takes} ) {
            my $gone = $self->_shifts_args($node) ? $self->_gone_at($node) : undef;
            if ( !defined $gone ) {
                my $list = $self->_list_of( $node->inputs->[0], $node );
                return $NONE if $list && $list->is_none;
                return $tied->join( ( $node->builtin_kind // '' ) eq 'takes_first' ? $list->first : $list->last ) if $list;
                return $tied->join( $self->_contents( $self->_container( $node->inputs->[0] ) ) )->join($UNDEF);
            }
            my $args  = $self->_args( $home[ $self->_number($node) ] );
            my $value = $self->_argument( $args, $gone );
            return $self->_may_lack( $args, $gone ) ? $value->join($UNDEF) : $value;
        }
        return $LIST if !$is->is_none && $self->_is_list($node);
        # (the one selected before is given by its name, or is the handle itself where it has none)
        $is = $is->join($HANDLE) if $kind eq 'selects_output';
        $is = $is->join($tied);
        return Chalk::Grammar::Perl::BuiltinTable::fact( $node->name, 'may_be_undef' ) ? $is->join($UNDEF) : $is;
    }
}
