# ABOUTME: The LLVM T2 builder: the lowering functor from a chalk IR graph to a graph of
# ABOUTME: Chalk::Target::LLVM::Node, typed in LLVM's types. Its methods are split by concern.
use 5.42.0;
use utf8;

# T1 is the Perl graph: its stamps are Perl types. T2 is the target's graph:
# each node carries the LLVM type its value is (perigrin, 2026-11-03). It is
# built fresh -- T1 is never mutated -- and may change shape: a conversion
# between representations is a node of its own (Convert), and so is a call of
# the runtime. Printing T2 decides nothing.
#
# THE REPRESENTATION IS CHOSEN HERE, ONCE. A merge whose arms are of one type
# is that type; arms of different types (a Num and a Str: T1 says Str) are a
# %Slot, each arm boxed into it, read back by its tag. That is the case T1's
# stamp-as-repr got wrong: `$c ? 0.1 + 0.2 : "x"` held as a %Str was its
# printed digits, and compared equal to 0.3.
#
# SLICE 1 is a program with no subs, loops or aggregates: constants,
# arithmetic, numeric comparisons, ?: and //, Concat, an %ENV read, print.
# A node no slice takes refuses the whole program by name (out(); lower_program
# returns undef and Chalk::Target::LLVM::lower dies with the reason).

package Chalk::Target::LLVM::Builder;

use Chalk::Regex::Graph;   # a constant regex as its own graph
use Chalk::MOP::Sub;
use Chalk::IR::Loader ();
use Chalk::IR::Graph;   # program_nodes, own_nodes, component: whose nodes are whose
use Chalk::Target::LLVM::Choices;
use Chalk::IR::Analysis::Ownership ();   # which calls end nothing their caller holds
use Chalk::IR::Analysis::Ranges ();   # integer_intervals, int_is_iv: T1's integer intervals


use Chalk::Target::LLVM::Node ();
use Chalk::Native ();   # the C functor: a call of Chalk::Native::NAME is a call of C's NAME
use Chalk::Target::LLVM::Printer ();   # its %CONVERT: which conversions there are

sub out ($why) { die "T2: out of its slices ($why)\n" }

# eval_regions_at(@nodes) -> { entry node address => the eval's Region }. A TRY MAKES NO NODE
# WHERE IT BEGINS, so a try or eval beginning its body names the same entry,
# and a map keyed by it kept one of the two: the outer catch was lost (re-audit
# 2026-11-23, section 3 H: `try { try { die } catch ($e) { die "o" } } catch
# ($e) { ... }` died "o"). Refused by name.
sub eval_regions_at (@nodes) {
    my %at;
    for my $r ( grep { $_->operation eq 'Region' && $_->can('eval_entry') && blessed( $_->eval_entry ) } @nodes ) {
        my $k = refaddr( $r->eval_entry );
        out('two evals entered at one node (a try whose body begins with a try or an eval)')
            if $at{$k} && $at{$k} != $r;
        $at{$k} = $r;
    }
    return \%at;
}

sub new_block ($b, $label) {
    my $blk = { label => $label . scalar($b->{fn}{blocks}->@*), nodes => [], term => undef };
    push $b->{fn}{blocks}->@*, $blk;
    return $b->{fn}{cur} = $blk;
}

sub emit ($b, %a) {
    my $n = Chalk::Target::LLVM::Node::_n(%a);
    push $b->{fn}{cur}{nodes}->@*, $n;
    return $n;
}

# ends_read_a_local() -> true where an END block may read a variable the
# program gives a `local` value: an `exit` or a die inside that `local` leaves
# it in force here (perl undoes it first), so such a way out is a named stop.
sub ends_read_a_local ($b) {
    my @end = map { Chalk::IR::Graph::program_nodes( $_->[1]->returns->[0] ) }
        grep { $_->[0] eq 'END' && blessed( $_->[1] ) } @Chalk::IR::Loader::PHASE_GRAPHS;
    return 0 unless @end;
    # (a method's or a code value's reads are anyone's)
    my $any = grep { $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) =~ /\A(?:method|dynamic_method|indirect)\z/ } @end;
    my $elem = $any || grep { $_->operation =~ /\A(?:Subscript|PostfixDeref|Exists|Slice)\z/ && !( blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq 'EntryDef' ) } @end;
    my %read = map { ( $_->symbol => 1 ) } grep { $_->operation eq 'EntryDef' } @end;
    $read{','} = $read{'\\'} = 1 if grep { $_->operation eq 'Call' && $_->is_builtin && ( $_->name // '' ) ne '' } @end;
    # shortcut: an END with a loop over $_ of its own is taken to read only that one
    delete $read{_} if grep { $_->operation eq 'LocalAlias' && ( $_->name // '' ) eq '_' } @end;
    for my $n ( _all_nodes( $b->{mop}, $b->{root_ret} ) ) {
        my $op = $n->operation;
        if ( $op eq 'LocalAlias' ) { return 1 if $any || $read{ $n->name // '' } }
        elsif ( $op eq 'EntryWrite' && $n->local ) { return 1 if $any || $read{ $n->inputs->[0]->symbol // '' } }
        elsif ( $op eq 'ElemRestore' ) {
            my $c = $n->inputs->[0];
            return 1 if $any || ( blessed($c) && $c->operation eq 'EntryDef' ? $read{ $c->symbol } : $elem );
        }
    }
    return 0;
}

# The program: its control chain walked forward from Start to its Return.
sub build ($b, $ret) {
    out('no Return') unless blessed($ret) && $ret->operation eq 'Return';
    # Back to Start: through a merge's Region and a loop's exit Proj.
    my $start = $ret;
    for (1 .. 100_000) {
        last if $start->operation eq 'Start';
        $start = $start->can('control_in') && blessed($start->control_in) ? $start->control_in
               : $start->operation =~ /\A(?:Region|Proj|Exc)\z/ ? $start->inputs->[0]
               : out('no way back to Start from ' . $start->operation);
    }
    $b->{fn}{ret} = $ret;
    # T1'S INTEGER INTERVALS, which an integer + - * asks before it is an i64
    # op (Chalk::IR::Analysis::Ranges::integer_intervals: run in T1; here where it has
    # not, a graph made without it).
    Chalk::IR::Analysis::Ranges::integer_intervals($ret);
    # (THE PROGRAM'S Return, for what asks of the whole program: in a sub,
    # {ret} is the sub's -- a question asked there first saw only the sub)
    $b->{root_ret} = $ret;
    $b->{fn}{own_nodes} = [ Chalk::IR::Graph::own_nodes($ret) ];
    $b->{fn}{eval_at} = eval_regions_at( $b->{fn}{own_nodes}->@* );
    $b->{fn}{evals} = [];

    $b->find_unversioned(Chalk::IR::Graph::own_nodes($ret));
    $b->settle_types( $b->{fn}{own_nodes}->@* );
    $b->schedule;
    $b->new_block('entry');
    $b->emit(op => 'SaveArgs', type => 'void');   # argv, for @ARGV
    # $^T: the time the program started, kept here for every read of it.
    $b->emit(op => 'GStore', type => 'void', inputs => [ $b->as( $b->emit(op => 'Time', type => 'i64'), '%Slot' ) ], attr => { global => $b->global_named("perl's start time") })
        if grep { $_->operation eq 'EntryDef' && ( $_->special_scalar // '' ) eq 'start_time' } _all_nodes($b->{mop}, $ret);
    # (a tie calls its class's methods too)
    # (and `isa`, and a method named at run time, look through it)
    my @destroys = $b->destroys;
    $b->make_mop if @destroys || $b->special_containers->%* || ( grep { $_->operation eq 'IsaOp' || $_->operation eq 'Call' && ( ( $_->dispatch_kind // '' ) =~ /\A(?:method|dynamic_method)\z/ || ( $_->builtin_kind // '' ) =~ /\A(?:binds|sub_defined|overloaded_op)\z/ ) } _all_nodes($b->{mop}, $ret) )
        || ( $b->{mop} && grep { my %o = $_->overloads; %o } $b->{mop}->classes );
    # (an object of one is an OBJECT, to reftype, isa and a string of it)
    if ( $b->{mop} ) {
        my @native = map { $_->name } grep { $_->is_feature_class } $b->{mop}->classes;
        $b->emit(op => 'ObjectClass', type => 'void', inputs => [ $b->const_str($_) ]) for sort @native;
    }
    $b->special_startup;
    $b->glob_stashes;
    # (a DESTROY that dies is a warning where warnings are on there)
    $b->emit(op => 'DestroysOn', type => 'void', attr => { warns => !!$b->warnings_may_be_on }) if @destroys;
    # $_ ALIASED (topic_alias): outside any alias it is $main::_ itself.
    $b->emit(op => 'GStore', type => 'void', attr => { global => $b->global_named('my::0topic') },
        inputs => [ $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named('main::_') }) ]) ])
        if $b->topic_alias;
    # PHASE BLOCKS, each a function as a sub is (its file lexicals shared as a
    # sub's are): a BEGIN runs first, in order, at the program's start; an END
    # is registered with atexit(3), which runs them last defined first at every
    # way out -- the main line's end, an exit, a die. Another phase is not T2's.
    for my $ph ( grep { blessed( $_->[1] ) } @Chalk::IR::Loader::PHASE_GRAPHS ) {
        my ( $kind, $g ) = @$ph;
        out("a $kind block") unless $kind =~ /\A(?:BEGIN|END)\z/;
        # A BEGIN TOUCHING A MAIN-LINE LEXICAL ran at compile time, before the
        # main line's `my`, which then leaves it (`my $x; BEGIN { $x = 5 }` is 5):
        # run first here, the `my` reset it. Refused.
        out('a BEGIN block reading or writing a lexical of the main program')
            # (a followed module's file lexical is not the main line's: its
            # start value is a BEGIN's to store -- B::SoN's start-up block;
            # nor is a `my` that file's own code alone uses, which names no
            # file: a file's graph is the one that says its package)
            if $kind eq 'BEGIN' && grep { $_->operation eq 'LexicalAccess' && ( $_->file || '1' ) eq '1' && ( $_->shared || !defined $_->inputs->[0] && !blessed( $_->mem_in ) ) }
                Chalk::IR::Graph::program_nodes( $g->returns->[0] )
            and !grep { $_->operation eq 'PackageMark' } Chalk::IR::Graph::program_nodes( $g->returns->[0] );
        my $sub = Chalk::MOP::Sub->new( name => "main::$kind", class => undef, graph => $g, params => ['@_'], uses_args => 1 );
        my $fn = $b->func( $sub, lc($kind) . '_' . ++$b->{nphase} );
        out("a $kind block read as taking arguments") if $fn->{nargs} || $fn->{list} || $fn->{closure};
        if ( $kind eq 'BEGIN' ) { $b->emit_call(op => 'Call', type => '%Slot', inputs => [], attr => { fn => $fn->{name} }) }
        else {
            out('more than 64 END blocks') if +($b->{atexit} // [])->@* >= 64;
            push $b->{atexit}->@*, $fn->{name};
            $b->emit(op => 'AtExit', type => 'void', attr => { fn => '@x_' . scalar $b->{atexit}->@* });
        }
    }
    $b->emit(op => 'EndsReadLocal', type => 'void') if $b->ends_read_a_local;
    $b->{fn}{jumps} = {};
    $b->walk($start);
    out('an early exit to a merge never reached') if $b->{fn}{jumps}->%*;
    $b->emit(op => 'RunEnds', type => 'void') if ( $b->{atexit} || @destroys ) && !$b->{fn}{cur}{dead};   # (the main line's end)
    $b->{fn}{cur}{term} = [ 'ret' ];
}

# emit_entry(%n): a node made at the function's entry (first block's start),
# where each `my` aggregate of the function is made.
sub emit_entry ($b, %a) {
    my $n = Chalk::Target::LLVM::Node::_n(%a);
    unshift $b->{fn}{blocks}[0]{nodes}->@*, $n;
    return $n;
}

# emit_entry_end(%n): a node made at the function's entry, after what is there
# (here, when the walk is still in it).
sub emit_entry_end ($b, %a) {
    return $b->emit(%a) if refaddr( $b->{fn}{cur} // 0 ) == refaddr( $b->{fn}{blocks}[0] );
    my $n = Chalk::Target::LLVM::Node::_n(%a);
    push $b->{fn}{blocks}[0]{nodes}->@*, $n;
    return $n;
}

sub global_of ($b, $n) {
    return '@t2_err' if $n->symbol eq '@';
    return $b->global_named( $n->qualified_name );
}

# global_named($name) -> the LLVM global for $name, one per name: letters
# and digits as they are, `_` as `__`, every other byte as `_XX` -- no two
# names one global (`\W+` as `_` made `$a::b_c` and `$a_b::c` one).
sub global_named ($b, $name) {
    return $b->{globals}{$name} //= do {
        my $id = $name;
        utf8::encode($id);
        $id =~ s/([^A-Za-z0-9])/ $1 eq '_' ? '__' : sprintf( '_%02X', ord $1 ) /ge;
        "\@g_$id";
    };
}

# A FIELD of the class feature: its key in the object's hash ("Stash::$x",
# a parent's field and a child's of one name kept apart) and its sigil.
sub field_of ($b, $n) {
    my $stash = $n->can('field_stash') ? $n->field_stash : undef;
    my $cls = defined $stash && $b->{mop} ? $b->{mop}->for_class($stash) : undef;
    out('a field of no known class') unless $cls;
    # perl numbers a class's fields after its parents' (the MOP from 0 in each)
    my $off = 0;
    for (my $p = $cls; defined $p->parent_name && length $p->parent_name; ) {
        $p = $b->{mop}->for_class( $p->parent_name ) // last;
        $off += scalar $p->fields;
    }
    my ($f) = grep { $_->fieldix + $off == ( $n->field_index // -1 ) } $cls->fields;
    out('a field of no known index') unless $f;
    return ( "$stash\::" . $f->name, $f->sigil );
}

# _list_use($call) -> true when what uses the call's value uses it as a list:
# an element of a list (an array literal, print's and a call's arguments,
# push's and join's), map's value, a return's list. Not B::SoN's `want`:
# `$o->m || "x"` is want=list, but perl calls it in scalar context there. A
# value used both ways is refused (one call, one context).

# list_only($n, $what): a list value (a slice, a range) is a list only where
# what takes it takes a list -- print's, a list's element, a builtin's list,
# a list assign, map's and grep's walk (its count and elements). Taken as a
# scalar (a slice's last element, a range's flip-flop) it is refused.
sub list_only ($b, $n, $what, %o) {
    for my $u (grep { blessed($_) } ( $n->consumers // [] )->@*) {
        # (A READ PINNED where it stands is a memory version and a control: a
        # later read's memory -- its mem_in --, a loop's or a merge's way in,
        # takes no value)
        my @pos = grep { blessed( $u->inputs->[$_] ) && refaddr( $u->inputs->[$_] ) == refaddr($n) } 0 .. $u->inputs->$#*;
        next unless @pos;
        my $op = $u->operation;
        # (an Exc's input is what may die, its way out: no value taken)
        next if $op =~ /\A(?:Loop|Region|If|Proj|Exc)\z/;
        next if $op eq 'Phi' && $u->memory;   # (a merge of memory versions)
        my $at0 = grep { $_ == 0 } @pos;
        # (a Return's second value is its sub's in scalar context: made there)
        next if $op eq 'Coerce' && !grep { blessed($_) && $_->operation ne 'Print' && !( $_->operation eq 'Return' && $_->inputs->@* == 2 ) } ( $u->consumers // [] )->@*;
        next if $op =~ /\A(?:ArrayLiteral|HashLiteral|Print|AliasList)\z/;
        next if $op eq 'Count' && $at0;
        # (the array itself, read at a later version)
        next if $op eq 'PostfixDeref' && $u->is_array_deref && $n->stamp_is('Array');   # static type
        # (a hash's: its elements, keys and values are the hash's own)
        next if $o{hash_ok} && $at0 && ( $op =~ /\A(?:Subscript|Exists|Delete)\z/
                                         || $op eq 'Call' && $u->takes_a_hash );
        next if $op eq 'Subscript' && $at0 && @pos == 1 && ( $u->can('kind') ? $u->kind // 'array' : 'array' ) eq 'array';
        next if $op eq 'Slice' && !grep { $_ == $u->inputs->$#* } @pos;   # its indices
        next if $op eq 'ListAppend' && !$at0;
        next if $op eq 'TernaryExpr' && !$at0;   # an arm: the choice's own use decides
        # (a sub's one value, a slice: made in its caller's context -- ctx_way)
        next if $op eq 'Return' && $n->operation eq 'Slice' && $u->inputs->@* == 1;
        # (or a way into the merge a sub returns)
        next if $op eq 'Phi' && ( $u->memory || ( $b->{fn}{ret_phi} // {} )->{ refaddr($u) } || ( $b->{fn}{unread_phi} // {} )->{ refaddr($u) } );
        # (a way into a merge of arrays: the merge is an array, its own use decides)
        next if $op eq 'Phi' && ( ( eval { $b->type_of($u) } // '' ) eq '%Array*' );
        next if $op eq 'Assign' && $u->can('targets') && defined $u->targets;
        next if $op eq 'Call' && ( $u->is_sub_call && !( $at0 && $u->has_receiver )
                                   || $u->takes_a_list && !$at0
                                   || $u->reorders_list );   # (sort's list, reverse's: every operand)
        out("$what taken as a scalar ($op)");
    }
}

# _value_read($n) -> some node takes $n's value as an input -- not only as its
# memory version (a later read of the array: its mem_in) or its control.
sub _value_read ($b, $n) {
    return _value_users($n) ? 1 : 0;
}

sub const_str ($b, $c) {
    $b->{strs}{$c} //= scalar keys $b->{strs}->%*;
    return $b->emit(op => 'ConstStr', type => '%Str', attr => { value => $c, id => $b->{strs}{$c} });
}

# _branch_choices($ret) -- every choice of the program whose arm works made a
# branch (Chalk::Target::LLVM::Choices), graph by graph.
sub _branch_choices ($b, $ret) {
    my $mop = $b->{mop};
    my @cls   = $mop ? $mop->classes : ();
    my @graph = map { $_->can('graph') ? $_->graph : () }
        ( map { ( $_->subs, $_->methods, $_->adjust_blocks, grep { defined } $_->constructor, $_->field_setup, map { $_->initializer } $_->fields ) } @cls );
    push @graph, ( map { $_->[1] } @Chalk::IR::Loader::PHASE_GRAPHS ), values %Chalk::IR::Loader::CODE_GRAPHS;
    my @main = Chalk::IR::Graph::own_nodes($ret);
    my %seen;
    # (a closure's body: its AnonSub's, or where that names none, its call's;
    # a sort's comparator)
    my $anon = sub (@n) {
        my @sub = map { $_->operation eq 'AnonSub' ? ( $_->sub, $_ ) : $_->operation eq 'Call' ? ( $_->target, $_->sort_cmp_sub ) : () } @n;
        return map { $_->graph } grep { blessed($_) && $_->can('graph') && $_->graph } @sub;
    };
    push @graph, $anon->(@main);
    $b->_branched(@main);
    while ( my $g = shift @graph ) {
        next if !blessed($g) || $seen{ refaddr($g) }++;
        push @graph, $anon->( $g->component );
        $b->_branch_graph($g);
    }
    return;
}

# _branched(@nodes) -> them with their choices branches, and which are lists
# settled (a choice asks it, and each merge made is new); _branch_graph($graph)
# -> $graph, its choices branches (one T2 makes itself, of a pattern or a tr,
# too).
sub _branched ( $b, @n ) {
    $b->settle_lists(@n);
    my @branched = Chalk::Target::LLVM::Choices->new( nodes => \@n, takes_aliases => sub ($call) { $b->takes_aliases($call) }, in_context => sub ($value) { _needs_context($value) } )->branched;
    $b->settle_lists(@branched);
    return @branched;
}

sub _branch_graph ( $b, $g ) {
    my @n    = $g->component;
    my %kept = map { ( refaddr($_) => 1 ) } $b->_branched(@n);
    $g->unmerge($_) for grep { !$kept{ refaddr($_) } } @n;
    return $g;
}

# _all_nodes($mop, $ret) -> the program's nodes and every package sub's.
# Listed once where $NODES is set (lower_program, its passes over T1 run).
our $NODES;
sub _all_nodes ($mop, $ret) {
    return _list_nodes($mop, $ret) unless $NODES;
    return ( $NODES->{ $ret ? refaddr($ret) : 0 } //= [ _list_nodes($mop, $ret) ] )->@*;
}
sub _list_nodes ($mop, $ret) {
    my @n = Chalk::IR::Graph::program_nodes($ret);
    for my $sub ( $mop ? map { ( $_->subs, $_->methods ) } $mop->classes : () ) {   # (a method, called on what no one knows the class of, too)
        push @n, $sub->graph->component if $sub->graph;
    }
    # (AN ADJUST BLOCK'S too: `new` runs it, so a method only it calls --
    # `ADJUST { $self->mark("d") }` -- must be in its stash, or the lookup
    # dies where perl finds it.)
    for my $adj ( $mop ? map { $_->adjust_blocks } $mop->classes : () ) {
        push @n, $adj->graph->component if $adj->can('graph') && $adj->graph;
    }
    # (A CONSTRUCTOR'S, and each field default's it calls: K::new, from the
    # wire -- a caller in it is the program's.)
    for my $cls ( $mop ? $mop->classes : () ) {
        push @n, $_->graph->component for grep { defined && $_->graph } $cls->constructor, $cls->field_setup;
        push @n, $_->graph->component for grep { $_->graph } grep { defined } map { $_->initializer } $cls->fields;
    }
    # (A PHASE BLOCK'S too: its method calls, its derefs, are the program's.)
    push @n, Chalk::IR::Graph::program_nodes( $_->[1]->returns->[0] )
        for grep { blessed( $_->[1] ) } @Chalk::IR::Loader::PHASE_GRAPHS;
    # (A SORT'S COMPARATOR too: a method only it calls.)
    # (AN ANON SUB'S BODY too, which no direct call may reach: called through a
    # code value its `print $_` went uncounted, and a foreach's alias of $_ was
    # lowered as a no-op -- `[][]` for perl's `[1][2]`, audit 16, class B.)
    my %seen;
    for ( my $i = 0; $i < @n; $i++ ) {
        my $x = $n[$i];
        my $cmp = $x->operation eq 'Call' && $x->can('sort_cmp_sub') && $x->sort_cmp_sub;
        next unless $x->operation eq 'AnonSub' || $cmp;
        my $g = $cmp ? ( blessed($cmp) && $cmp->can('graph') ? $cmp->graph : undef ) : blessed( $x->sub ) && $x->sub->can('graph') ? $x->sub->graph : $x->graph;
        next unless blessed($g) && !$seen{ refaddr($g) }++;
        push @n, map { Chalk::IR::Graph::program_nodes($_) } $g->returns->@*;
    }
    return @n;
}

# The builder's methods by concern, each file `package Chalk::Target::LLVM::Builder`.
use Chalk::Target::LLVM::Builder::Control ();
use Chalk::Target::LLVM::Builder::Values ();
use Chalk::Target::LLVM::Builder::Shape ();
use Chalk::Target::LLVM::Builder::Variables ();
use Chalk::Target::LLVM::Builder::Containers ();
use Chalk::Target::LLVM::Builder::Calls ();
use Chalk::Target::LLVM::Builder::Regex ();

1;
