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
use Chalk::IR::Analysis ();   # integer_intervals, int_is_iv: T1's integer intervals


use Chalk::Target::LLVM::Node ();
use Chalk::Native ();   # the C functor: a call of Chalk::Native::NAME is a call of C's NAME
use Chalk::Target::LLVM::Printer ();   # its %CONVERT: which conversions there are

sub out { die "T2: out of its slices ($_[0])\n" }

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
    $b->_branch_choices($ret);
    # T1'S INTEGER INTERVALS, which an integer + - * asks before it is an i64
    # op (Chalk::IR::Analysis::integer_intervals: run in T1; here where it has
    # not, a graph made without it).
    Chalk::IR::Analysis::integer_intervals($ret);
    # (THE PROGRAM'S Return, for what asks of the whole program: in a sub,
    # {ret} is the sub's -- a question asked there first saw only the sub)
    $b->{root_ret} = $ret;
    $b->{fn}{own_nodes} = [ Chalk::IR::Graph::own_nodes($ret) ];
    $b->{fn}{eval_at} = eval_regions_at( $b->{fn}{own_nodes}->@* );
    $b->{fn}{evals} = [];
    $b->{fn}{passed} = [ grep { $_->operation eq 'MemStart' } Chalk::IR::Graph::own_nodes($ret) ];
    $b->index_readers(Chalk::IR::Graph::own_nodes($ret));
    $b->new_block('entry');
    $b->emit(op => 'SaveArgs', type => 'void');   # argv, for @ARGV
    # $^T: the time the program started, kept here for every read of it.
    $b->emit(op => 'GStore', type => 'void', inputs => [ $b->as( $b->emit(op => 'Time', type => 'i64'), '%Slot' ) ], attr => { global => $b->global_named("perl's start time") })
        if grep { $_->operation eq 'EntryDef' && ( $_->special_scalar // '' ) eq 'start_time' } _all_nodes($b->{mop}, $ret);
    # (a tie calls its class's methods too)
    # (and `isa`, and a method named at run time, look through it)
    $b->make_mop if $b->special_containers->%* || ( grep { $_->operation eq 'IsaOp' || $_->operation eq 'Call' && ( ( $_->dispatch_kind // '' ) =~ /\A(?:method|dynamic_method)\z/ || ( $_->builtin_kind // '' ) =~ /\A(?:binds|sub_defined|overloaded_op)\z/ ) } _all_nodes($b->{mop}, $ret) )
        || ( $b->{mop} && grep { my %o = $_->overloads; %o } $b->{mop}->classes );
    $b->special_startup;
    $b->glob_stashes;
    # $_ ALIASED (topic_alias): outside any alias it is $main::_ itself.
    $b->emit(op => 'GStore', type => 'void', attr => { global => $b->global_named('my::0topic') },
        inputs => [ $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named('main::_') }) ]) ])
        if $b->topic_alias;
    $b->make_constant_arrays(Chalk::IR::Graph::own_nodes($ret));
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
    $b->{fn}{jumps} = {};
    $b->walk($start);
    out('an early exit to a merge never reached') if $b->{fn}{jumps}->%*;
    $b->emit(op => 'RunEnds', type => 'void') if $b->{atexit} && !$b->{fn}{cur}{dead};   # (the main line's end)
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

# _is_list($n): a value that is a list in perl's list context -- its stamp
# says so, or it is an array or hash variable (stamped Unknown).
sub _is_list ($n) {
    # A CALL IN LIST CONTEXT: its result is a list (of one value, maybe). Its
    # use decides, not its stamp (a call stamped List is a scalar's in `my $n =`).
    return _list_use($n) if $n->operation eq 'Call' && $n->is_sub_call;
    return 0 if _unpacks_one_float($n);
    # (AN ELEMENT IS ONE VALUE, whatever its stamp: `$_[0]` may be stamped Array)
    return 0 if $n->operation eq 'Subscript';
    return 1 if ( $n->stamp // '' ) =~ /\A(?:List|Array|Hash)\z/; # static type
    return 1 if $n->operation eq 'Call' && $n->gives_a_list;
    # A MATCH IN LIST CONTEXT (B::SoN stamps it Boolean): by what takes it.
    return _match_in_list($n) if $n->operation =~ /\A(?:RegexMatch|Match)\z/;
    return 1 if $n->operation =~ /\A(?:LexicalAccess|Parameter)\z/ && ( $n->sigil // '' ) =~ /\A[@%]\z/;
    # (a merge of an array's or a hash's versions, B::SoN's stamp Unknown or
    # Hash: `@p` after a loop that whole-assigns it -- one it refuses is
    # refused where it is typed)
    return 1 if $n->operation eq 'Phi' && !$n->memory && eval { Chalk::Target::LLVM::Builder::agg_versions(undef, $n) };
    return 1 if $Chalk::Target::LLVM::Builder::LIST_FIELD{ refaddr($n) };
    return 1 if _refs_each_item($n);
    # (A CHOICE ONE ARM OF WHICH IS A LIST, `my @i = $c ? @$a : $a`: B::SoN
    # stamps it by both arms, Unknown -- in scalar context the arm is a Count)
    return 1 if $n->operation eq 'TernaryExpr' && grep { blessed($_) && _is_list($_) } $n->inputs->@[ 1, 2 ];
    # (or built as a branch: `my @i = $c->op ? $r->m->@* : $s`)
    return 1 if $n->operation eq 'Phi' && !$n->memory && blessed( $n->region ) && $n->region->operation eq 'Region'
        && grep { blessed($_) && !( $_->operation eq 'Call' && $_->is_sub_call ) && _is_list($_) } $n->inputs->@*;
    return 0;
}

# _unpacks_one_float($n) -> an unpack of a constant `d<` or `f<`: one value,
# in a list or not (a string too short, where they differ, a stop).
sub _unpacks_one_float ($n) {
    return 0 unless $n->operation eq 'Call' && $n->can('builtin_kind') && ( $n->builtin_kind // '' ) eq 'unpacked';
    my ($t) = grep { blessed($_) } $n->inputs->@*;
    return blessed($t) && $t->operation eq 'Constant' && ( $t->value // '' ) =~ /\A[df]<\z/ ? 1 : 0;
}

# _refs_each_item($Ref) -> `\(c ? ($x, $y) : ())`: perl's reference of a list
# written out is a list of a reference to each item (B::SoN stamps the Ref
# ArrayRef) -- a choice, an arm a list of items or one, each a scalar T2
# makes a reference to (scalar_ref). (`\(c ? @a : @b)` is a reference to the
# array taken: not this.)
sub _refs_each_item ($n) {
    return 0 unless blessed($n) && $n->operation eq 'Ref' && !$n->each;
    my $t = $n->inputs->[0];
    return 0 unless blessed($t) && $t->operation eq 'TernaryExpr';
    my $lit = sub ($x) { blessed($x) && $x->operation eq 'ArrayLiteral' && !defined $x->symbol && ( $x->stamp // '' ) eq 'Array' };   # static type
    my @arms = $t->inputs->@[1, 2];
    return 0 unless grep { $lit->($_) } @arms;
    for my $a (@arms) {
        my @items = $lit->($a) ? $a->inputs->@* : ($a);
        return 0 if grep { !Chalk::Target::LLVM::Builder::_scalar_ref_of($_) } @items;
    }
    return 1;
}

# _match_in_list($match) -> 1 if what takes the match takes a list: print (a
# Coerce B::SoN put there is no scalar context), a list's element, a sub
# call's argument, a builtin's list (Call::takes_a_list), a list assignment.
# Returned, its context is the caller's: refused.
sub _match_in_list ($n) {
    my $list = 0;
    for my $c ( grep { blessed($_) } ( $n->consumers // [] )->@* ) {
        my $op = $c->operation;
        # (a value it takes: a statement after a pinned match that takes the
        # match as its memory version names it by mem_in, not an input)
        my @args = $c->inputs->@*;
        next unless grep { blessed($_) && refaddr($_) == refaddr($n) } @args;
        my $is_in = sub ($x) { grep { blessed($_) && refaddr($_) == refaddr($x) } @args };
        # (returned: the sub gives its list or its truth by its caller's context -- func)
        next if $op eq 'Return' && $c->inputs->@* == 1;
        Chalk::Target::LLVM::Builder::out('a match returned (its context is its caller\'s)') if $op eq 'Return';
        if ( $op eq 'Coerce' && grep { blessed($_) && $_->operation eq 'Print' } ( $c->consumers // [] )->@* ) { $list = 1; next }
        $list = 1 if $op =~ /\A(?:Print|ArrayLiteral|ListAppend)\z/ && $is_in->($n);
        $list = 1 if $op eq 'Call' && $c->is_sub_call;
        $list = 1 if $op eq 'Call' && $c->takes_a_list;
        $list = 1 if $op eq 'Call' && $c->reorders_list;
        $list = 1 if $op eq 'HashLiteral';
        # (a list assign's values, not its targets: `my ($p, $q) = (m//, c())`)
        $list = 1 if $op eq 'Assign' && $c->can('targets') && defined $c->targets
            && grep { blessed( $args[$_] ) && refaddr( $args[$_] ) == refaddr($n) } $c->targets .. $#args;
        $list = 1 if $op eq 'Assign' && blessed( $c->inputs->[-1] ) && refaddr( $c->inputs->[-1] ) == refaddr($n)
            && ( ( $c->can('targets') && defined $c->targets ) || grep { blessed($_) && $_->can('sigil') && ( $_->sigil // '' ) =~ /\A[\@%]\z/ } $c->inputs->@[ 0 .. $c->inputs->$#* - 1 ] );
    }
    return $list;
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
our %PRINTED;
our %LIST_FIELD;
sub _list_use ($c) {
    # (CALLED IN SCALAR CONTEXT by perl's own op -- B::SoN's want=scalar,
    # `my $l = $n->name; ... push @f, $l` folded to the call -- is a scalar
    # wherever its value goes: perl called it once, for one value)
    return 0 if ( $c->can('want') ? $c->want // '' : '' ) eq 'scalar';
    my ($list, $scalar) = _use_counts($c, {});
    out('a call used both as a list and as a scalar') if $list && $scalar;
    return $list ? 1 : 0;
}

# _use_counts($n, $seen) -> (list uses, scalar uses) of $n's value; a merge
# it is a way into is used as the merge is.
sub _use_counts ($c, $seen_phi) {
    my ($list, $scalar) = (0, 0);
    $list++ if $PRINTED{ refaddr($c) };
    my %seen;
    for my $u (grep { blessed($_) && !$seen{ refaddr($_) }++ } ( $c->consumers // [] )->@*) {
        my $op = $u->operation;
        # (the call as a memory version -- a read after it, a store's memory
        # -- is its mem_in, no input: not a use of its value)
        my @pos = grep { blessed( $u->inputs->[$_] ) && refaddr( $u->inputs->[$_] ) == refaddr($c) } 0 .. $u->inputs->$#*;
        # (a scalar Assign's last input, its value, is not counted -- a LIST
        # assign's is its list: `my ($x, $y) = f()`)
        @pos = grep { $_ != $u->inputs->$#* } @pos if $u->operation eq 'Assign'
            && !( $u->can('targets') && defined $u->targets );
        # (a control node's first input is its control: a call on the chain
        # before a loop is the Loop's way in, not a use of its value)
        # (nor is an Exc's: its way out if it dies)
        @pos = () if $op =~ /\A(?:Loop|Region|Proj|Exc)\z/;
        @pos = grep { $_ != 0 } @pos if $op eq 'If';
        next unless @pos;
        my $at0 = grep { $_ == 0 } @pos;   # (a bare grep in an || chain takes the rest as its list)
        my $at1 = grep { $_ == 1 } @pos;
        # (a hash literal's items are a list too: `(a => f(), b => 1)` calls f
        # for a list, as many items as it returns -- fifth final audit, Q16.
        # Only where nothing else reads the call: `%h = f()` counted too, in
        # a loop's test, counted the hash's list wrong -- refused there, as
        # a call read both ways is.)
        my $only_hash = $op eq 'HashLiteral' && !grep {
            my $o = $_;
            blessed($o) && refaddr($o) != refaddr($u) && $o->operation !~ /\A(?:Loop|Region|Proj|Exc)\z/ && !( $o->operation eq 'Phi' && $o->memory )
                && grep { blessed($_) && refaddr($_) == refaddr($c) } $o->inputs->@*
        } ( $c->consumers // [] )->@*;
        if ($op eq 'ArrayLiteral' || $only_hash || $op eq 'Print'
            || $op eq 'Call' && ( $u->dispatch_kind // '' ) eq 'direct'
            || $op eq 'Call' && ( $u->dispatch_kind // '' ) =~ /\A(?:method|indirect)\z/ && !$at0   # not the invocant, nor the code
            || $op eq 'Call' && $u->takes_a_list && !$at0   # (push's list, join's: not its array, its separator)
            || $op eq 'Call' && $u->reorders_list   # (sort's list, reverse's: every operand)
            || $op eq 'ListAppend' && $at1
            || $op eq 'Slice' && defined $u->index_count   # (a list slice's list and indices, `(f())[0]`)
            || $op eq 'Return' && $u->inputs->@* == 2 && $at0
            || $op eq 'Assign' && $u->can('targets') && defined $u->targets) { $list++ }   # `my ($x, $y) = f()`
        elsif ($op eq 'Coerce' && $PRINTED{ refaddr($c) }) { }   # print's (counted above)
        elsif ($op eq 'Phi' && $u->memory) { }   # (the call as a memory version: no value)
        # (the value of an eval in list context: its last statement is in list context -- trd1138)
        elsif ($op eq 'Phi' && ( _eval_want_of($u) // '' ) eq 'list') { $list++ }
        elsif ($op eq 'Phi' && !$u->memory && blessed( $u->region ) && $u->region->operation eq 'Region'
               && ( $u->stamp // '' ) =~ /\A(?:List|Array)\z/) {   # static type
            # a merge of lists: its own use decides (`my @c = $p ? two() : ()`)
            # (a merge of scalars is one value: T2 takes the call's scalar)
            next if $seen_phi->{ refaddr($u) }++;
            my ($l, $s) = _use_counts($u, $seen_phi);
            $list += $l; $scalar += $s;
        }
        elsif ($op =~ /\A(?:Phi|Return)\z/) { }   # a loop's merge or a tail call: its own use decides
        else { $scalar++ }
    }
    return ($list, $scalar);
}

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
        next if $op eq 'Coerce' && !grep { blessed($_) && $_->operation ne 'Print' } ( $u->consumers // [] )->@*;
        next if $op =~ /\A(?:ArrayLiteral|HashLiteral|Print|AliasList)\z/;
        next if $op eq 'Count' && $at0;
        # (a hash's: its elements, keys and values are the hash's own)
        next if $o{hash_ok} && $at0 && ( $op =~ /\A(?:Subscript|Exists|Delete)\z/
                                         || $op eq 'Call' && $u->takes_a_hash );
        next if $op eq 'Subscript' && $at0 && @pos == 1 && ( $u->can('kind') ? $u->kind // 'array' : 'array' ) eq 'array';
        next if $op eq 'Slice' && !grep { $_ == $u->inputs->$#* } @pos;   # its indices
        next if $op eq 'ListAppend' && !$at0;
        next if $op eq 'TernaryExpr' && !$at0;   # an arm: the choice's own use decides
        # (a sub's one value, a slice: made in its caller's context -- ctx_way)
        next if $op eq 'Return' && $n->operation eq 'Slice' && $u->inputs->@* == 1;
        # (a way into a merge of arrays: the merge is an array, its own use decides)
        next if $op eq 'Phi' && ( ( eval { $b->phi_type($u) } // '' ) eq '%Array*' );
        next if $op eq 'Assign' && $u->can('targets') && defined $u->targets;
        next if $op eq 'Call' && ( $u->is_sub_call && !( $at0 && ( $u->dispatch_kind // '' ) =~ /\A(?:method|indirect)\z/ )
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
    # (a closure's body: its AnonSub's, or where that names none, its call's)
    my $anon = sub (@n) {
        my @sub = map { $_->operation eq 'AnonSub' ? ( $_->sub, $_ ) : $_->operation eq 'Call' && $_->can('target') ? $_->target : () } @n;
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

# _branched(@nodes) -> them with their choices branches; _branch_graph($graph)
# -> $graph, its choices branches (one T2 makes itself, of a pattern or a tr,
# too).
sub _branched ( $b, @n ) {
    return Chalk::Target::LLVM::Choices->new( nodes => \@n, takes_aliases => sub ($call) { $b->takes_aliases($call) }, in_context => \&_needs_context )->branched;
}

sub _branch_graph ( $b, $g ) {
    my @n    = $g->component;
    my %kept = map { ( refaddr($_) => 1 ) } $b->_branched(@n);
    $g->unmerge($_) for grep { !$kept{ refaddr($_) } } @n;
    return $g;
}

# _all_nodes($mop, $ret) -> the program's nodes and every package sub's.
sub _all_nodes ($mop, $ret) {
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
    # (AN ANON SUB'S BODY too, which no direct call may reach: called through a
    # code value its `print $_` went uncounted, and a foreach's alias of $_ was
    # lowered as a no-op -- `[][]` for perl's `[1][2]`, audit 16, class B.)
    my %seen;
    for ( my $i = 0; $i < @n; $i++ ) {
        my $x = $n[$i];
        next unless $x->operation eq 'AnonSub';
        my $g = blessed( $x->sub ) && $x->sub->can('graph') ? $x->sub->graph : $x->graph;
        next unless blessed($g) && !$seen{ refaddr($g) }++;
        push @n, map { Chalk::IR::Graph::program_nodes($_) } $g->returns->@*;
    }
    return @n;
}

# The builder's methods by concern, each file `package Chalk::Target::LLVM::Builder`.
use Chalk::Target::LLVM::Builder::Control ();
use Chalk::Target::LLVM::Builder::Values ();
use Chalk::Target::LLVM::Builder::Variables ();
use Chalk::Target::LLVM::Builder::Containers ();
use Chalk::Target::LLVM::Builder::Calls ();
use Chalk::Target::LLVM::Builder::Regex ();

1;
