# ABOUTME: T2's second pass: what each value is -- a list to perl or one value, and the LLVM type that holds it --
# ABOUTME: settled once for a graph, before any of it is lowered.
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Builder;

our ( %SCALAR, %ARITH, %CMP );   # (Builder::Values')

# _is_list($n): a value that is a list in perl's list context -- its stamp
# says so, or it is an array or hash variable (stamped Unknown).
sub _is_list ($n) {
    my $is = $n->shape('list') // _settle( $n, 'list' );
    die $is->$* if ref $is;
    return $is;
}

# _settle($node, $what, $b) -> what it is ('list' or 'type'), by its rule, kept
# on it. (A refusal is an answer: a reference to why, for whoever asks.)
sub _settle ( $n, $what, $b = undef ) {
    my $is;
    $is = \"$@" unless eval { $is = ( $what eq 'list' ? _list_rule($n) : $b->_type_rule($n) ) || 0; 1 };
    $n->set_shape( $what, $is );
    return $is;
}

# _with_unread(@nodes) -> them, and what a graph's nodes leave out: a merge no
# one reads (its Region knows it), and what that is made of.
sub _with_unread (@q) {
    my ( %seen, @all );
    while ( defined( my $n = shift @q ) ) {
        next if !blessed($n) || $seen{ refaddr($n) }++;
        push @all, $n;
        push @q, $n->inputs->@*;
        push @q, grep { blessed($_) && $_->operation eq 'Phi' && blessed( $_->region ) && refaddr( $_->region ) == refaddr($n) } $n->consumers->@* if $n->operation =~ /\A(?:Region|Loop)\z/;
    }
    return @all;
}

# settle_lists(@nodes) -- which are lists to perl.
sub settle_lists ( $b, @nodes ) {
    my @all = _with_unread(@nodes);
    for my $n (@all) {
        # A CALL print TAKES THROUGH A COERCE is in list context (print's list).
        # (want=list too: a Coerce before print is also a scalar's -- `my $n =
        # f(); print $n` is the call, coerced, B::SoN having folded $n)
        if ( $n->operation eq 'Print' ) {
            # (or a merge of such: `print $c ? f() : "none"`)
            $_->set_shape( 'printed', 1 ) for grep { blessed($_) && ( $_->operation eq 'Call' && ( $_->can('want') ? $_->want // '' : '' ) eq 'list' || $_->operation eq 'Phi' && $_->stamp_is('List') ) }   # static type
                map { $_->inputs->[0] } grep { blessed($_) && $_->operation eq 'Coerce' } $n->inputs->@*;
        }
        # AN ARRAY OR HASH FIELD is a list wherever a list is asked (B::SoN
        # stamps its FieldAccess Scalar, or by its first value).
        $n->set_shape( 'list', 1 ) if $n->operation eq 'FieldAccess' && ( ( eval { $b->field_of($n) } )[1] // '$' ) =~ /\A[@%]\z/;
    }
    for my $n ( grep { !defined $_->shape('list') } @all ) { _settle( $n, 'list' ) }
    return;
}

# settle_types(@nodes) -- the LLVM type of each, a function's own.
#
# A MERGE OF NUMBERS is an i64 or a double while each way in is, else a %Slot
# (number_phi_type), and a loop's merge is a way into itself: each is taken
# as narrow, and made wide where a way in is found wide so, until none is.
sub settle_types ( $b, @nodes ) {
    my @all    = _with_unread(@nodes);
    my @number = grep { $_->operation eq 'Phi' && !$_->memory && $_->stamp_is(qw(Int Num)) && !defined $_->shape('wide') } @all;
    my $more   = @number;
    while ($more) {
        local $b->{guessed} = {};
        my @wide = grep { !$_->shape('wide') && eval { $b->_wide_way_in($_) } } @number;
        $_->set_shape( 'wide', 1 ) for @wide;
        $more = @wide;
    }
    $_->set_shape( 'wide', 0 ) for grep { !$_->shape('wide') } @number;
    for my $n ( grep { !defined $_->shape('type') } @all ) { _settle( $n, 'type', $b ) }
    return;
}

sub _list_rule ($n) {
    # A CALL IN LIST CONTEXT: its result is a list (of one value, maybe). Its
    # use decides, not its stamp (a call stamped List is a scalar's in `my $n =`).
    return _list_use($n) if $n->operation eq 'Call' && $n->is_sub_call;
    return 0 if _unpacks_one_value($n) || _splices_for_one($n);
    # (AN ELEMENT IS ONE VALUE, whatever its stamp: `$_[0]` may be stamped Array)
    return 0 if $n->operation eq 'Subscript';
    return 1 if $n->stamp_is(qw(List Array Hash)); # static type
    return 1 if $n->operation eq 'Call' && $n->gives_a_list;
    # A MATCH IN LIST CONTEXT (B::SoN stamps it Boolean): by what takes it.
    return _match_in_list($n) if $n->operation =~ /\A(?:RegexMatch|Match)\z/;
    return 1 if $n->operation =~ /\A(?:LexicalAccess|Parameter)\z/ && ( $n->sigil // '' ) =~ /\A[@%]\z/;
    # (a merge of an array's or a hash's versions, B::SoN's stamp Unknown or
    # Hash: `@p` after a loop that whole-assigns it -- one it refuses is
    # refused where it is typed)
    return 1 if $n->operation eq 'Phi' && !$n->memory && eval { Chalk::Target::LLVM::Builder::agg_versions(undef, $n) };

    return 1 if _refs_each_item($n);
    # (A CHOICE ONE ARM OF WHICH IS A LIST, `my @i = $c ? @$a : $a`: B::SoN
    # stamps it by both arms, Unknown -- in scalar context the arm is a Count)
    return 1 if $n->operation eq 'TernaryExpr' && grep { blessed($_) && _is_list($_) } $n->inputs->@[ 1, 2 ];
    # (`$x // f()`: $x is one value, f's list the other arm)
    return 1 if $n->operation eq 'DefinedOr' && blessed( $n->inputs->[1] ) && _is_list( $n->inputs->[1] );
    # (or built as a branch: `my @i = $c->op ? $r->m->@* : $s`)
    return 1 if $n->operation eq 'Phi' && !$n->memory && blessed( $n->region ) && $n->region->operation eq 'Region'
        && grep { blessed($_) && !( $_->operation eq 'Call' && $_->is_sub_call ) && _is_list($_) } $n->inputs->@*;
    return 0;
}

# _unpacks_one_value($n) -> an unpack of a constant `d<`, `f<`, `q` or `H16`: one value,
# in a list or not (a string too short, where they differ, a stop; H gives what digits there are).
sub _unpacks_one_value ($n) {
    return 0 unless $n->operation eq 'Call' && $n->can('builtin_kind') && ( $n->builtin_kind // '' ) eq 'unpacked';
    my ($t) = grep { blessed($_) } $n->inputs->@*;
    return blessed($t) && $t->operation eq 'Constant' && ( $t->value // '' ) =~ /\A(?:[df]<|q|H(?:\d+|\*)?)\z/ ? 1 : 0;
}

# _splices_for_one($n) -> a splice in scalar context: the last element removed.
sub _splices_for_one ($n) {
    return $n->operation eq 'Call' && $n->is_builtin && ( $n->builtin_kind // '' ) eq 'spliced' && ( $n->want // '' ) eq 'scalar' ? 1 : 0;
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
    my $lit = sub ($x) { blessed($x) && $x->operation eq 'ArrayLiteral' && !defined $x->symbol && $x->stamp_is('Array') };   # static type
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

sub _list_use ($c) {
    # (CALLED IN SCALAR CONTEXT by perl's own op -- B::SoN's want=scalar,
    # `my $l = $n->name; ... push @f, $l` folded to the call -- is a scalar
    # wherever its value goes: perl called it once, for one value)
    return 0 if ( $c->can('want') ? $c->want // '' : '' ) eq 'scalar';
    return 1 if _of_both_faces($c);
    my ($list, $scalar) = _use_counts($c, {});
    out('a call used both as a list and as a scalar') if $list && $scalar;
    return $list ? 1 : 0;
}

# _of_both_faces($call) -> true for a call that ends a returned list, `return
# ( @n, f() )`: its list there and its scalar the list's own, by the context
# this sub is called in, which it is handed (set_want). B::SoN states none.
sub _of_both_faces ($c) {
    return 0 if defined( $c->can('want') ? $c->want : undef );
    my @u = grep { my $u = $_; blessed($u) && $u->operation !~ /\A(?:Loop|Region|Proj|Exc|If)\z/ && !( $u->operation eq 'Phi' && $u->memory )
        && grep { blessed($_) && refaddr($_) == refaddr($c) } $u->inputs->@* } ( $c->consumers // [] )->@*;
    my @scalar = grep { $_->operation eq 'Coerce' && ( $_->to_repr // '' ) eq 'Scalar' && _is_returned($_) } @u;
    my @list   = grep { $_->operation eq 'ArrayLiteral' && !defined $_->symbol && _is_returned($_) } @u;
    return @scalar && @list && @scalar + @list == @u ? 1 : 0;
}

# _is_returned($value) -> true where all that reads it is a Return, itself or
# through a merge of ways.
sub _is_returned ($v) {
    my @u = grep { blessed($_) } ( $v->consumers // [] )->@*;
    return @u && !grep { !( $_->operation eq 'Return' || $_->operation eq 'Phi' && !$_->memory && _is_returned($_) ) } @u;
}

# _use_counts($n, $seen) -> (list uses, scalar uses) of $n's value; a merge
# it is a way into is used as the merge is.
sub _use_counts ($c, $seen_phi) {
    my ($list, $scalar) = (0, 0);
    $list++ if $c->shape('printed');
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
        @pos = () if $op eq 'ScopeDrop';   # (its scope's end: whichever it was called for)
        next unless @pos;
        my $at0 = grep { $_ == 0 } @pos;   # (a bare grep in an || chain takes the rest as its list)
        # (a hash literal's items are a list too: `(a => f(), b => 1)` calls f
        # for a list, as many items as it returns -- fifth final audit, Q16.
        # Only where nothing else reads the call: `%h = f()` counted too, in
        # a loop's test, counted the hash's list wrong -- refused there, as
        # a call read both ways is.)
        my $only_hash = $op eq 'HashLiteral' && !grep {
            my $o = $_;
            blessed($o) && refaddr($o) != refaddr($u) && $o->operation !~ /\A(?:Loop|Region|Proj|Exc)\z/ && !( $o->operation eq 'Phi' && $o->memory )
                && grep { blessed($_) && refaddr($_) == refaddr($c) } $o->inputs->@[ ( $o->operation eq 'If' ? 1 : 0 ) .. $o->inputs->$#* ]
        } ( $c->consumers // [] )->@*;
        if ($op eq 'ArrayLiteral' || $only_hash || $op eq 'Print'
            || $op eq 'Call' && ( $u->dispatch_kind // '' ) eq 'direct'
            || $op eq 'Call' && ( $u->dispatch_kind // '' ) =~ /\A(?:method|indirect)\z/ && !( $at0 && $u->has_receiver )   # not the invocant, nor the code
            || $op eq 'Call' && $u->takes_a_list && !$at0   # (push's list, join's: not its array, its separator)
            || $op eq 'Call' && $u->reorders_list   # (sort's list, reverse's: every operand)
            || $op eq 'ListAppend' && grep( { $_ > 0 } @pos )   # (any of a map block's items, not its list so far)
            || $op eq 'Slice' && defined $u->index_count   # (a list slice's list and indices, `(f())[0]`)
            || $op eq 'Return' && $u->inputs->@* == 2 && $at0
            || $op eq 'Assign' && $u->can('targets') && defined $u->targets) { $list++ }   # `my ($x, $y) = f()`
        elsif ($op eq 'Coerce' && $c->shape('printed')) { }   # print's (counted above)
        elsif ($op eq 'Phi' && $u->memory) { }   # (the call as a memory version: no value)
        # (the value of an eval in list context: its last statement is in list context -- trd1138)
        elsif ($op eq 'Phi' && ( _eval_want_of($u) // '' ) eq 'list') { $list++ }
        elsif (( $op eq 'Phi' && !$u->memory && blessed( $u->region ) && $u->region->operation eq 'Region' || $u->_is_choice && !$at0 )
               && ( $u->stamp_is(qw(List Array))   # static type
                   # (a `//` is not typed by a list arm: perl called for a list)
                   || $op eq 'DefinedOr' && ( ( $c->can('want') ? $c->want : undef ) // '' ) eq 'list' ) ) {
            # a merge of lists, or a choice not yet made one (Choices): its own
            # use decides (`my @c = $p ? two() : ()`)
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

# THE T2 TYPE of what a builtin is declared to return: an Int an i64, a Str a
# %Str, a List an %Array* (each such builtin is refused in scalar context:
# list_only, array_value's each). Any other -- a Scalar, a number that may be
# an IV, a UV or an NV, a yes or no (1 or ''), anything that may be undef --
# a %Slot, read by its tag.
my %DECLARED = (Int => 'i64', Str => '%Str', List => '%Array*');

# builtin_type($node) -> a builtin's T2 type where its family makes it one in
# every context (from what T1 says it returns), else undef. The scalar
# family's is its stamp's, as any value's (reverse's a list in a list). An
# object family's is a %Slot: a reference, its class or its kind, each the
# runtime's answer, read by its tag.
sub builtin_type ($v) {
    return undef unless $v->operation eq 'Call';
    my $fam = $v->builtin_family // return undef;
    return undef if $fam eq 'scalar';
    return '%Slot' if $fam eq 'object' || $v->may_be_undef;
    return $DECLARED{ $v->result_type // '' } // '%Slot';
}

# The T2 type a T1 value is, decided once.
sub type_of ($b, $v) {
    if ( my $guessed = $b->{guessed} ) { return $guessed->{ refaddr($v) } //= $b->_type_rule($v) }
    my $is = $v->shape('type') // _settle( $v, 'type', $b );
    die $is->$* if ref $is;
    return $is;
}

sub _type_rule ($b, $v) {
    my $op = $v->operation;
    # ARITHMETIC UNDER `use integer` is an IV; a comparison an i1; -"abc" a string still.
    return $CMP{$op} ? 'i1' : $op eq 'Negate' && $b->type_of( $v->inputs->[0] ) =~ /\A%(?:Slot|Str)\z/ ? '%Slot' : 'i64'
        if _integer_op($v);
    return $b->type_of( $v->inputs->[0] ) if $op eq 'Copy' || $op eq 'ReadOnly';   # (B::SoN's new scalar of its input's value)
    return '%Array*' if $op eq 'AliasList';   # (B::SoN's element scalars of an array: an array of its cells)
    return '%Slot' if $op eq 'EnvRead' || $op eq 'DefinedOr' || $op eq 'RegexCapture' || $op eq 'Wantarray';   # may be undef (a capture: its group took no part)
    return '%Slot' if $v->stamp_is('Regex');   # a qr value: an object of class Regexp
    return '%Array*' if $op =~ /\A(?:RegexMatch|Match)\z/ && _is_list($v);   # a match in list context: its list
    return '%Slot' if _splices_for_one($v);
    if ($op eq 'Call' && $v->splits_a_string) {
        # IN SCALAR CONTEXT split gives its count of fields (not T2's yet)
        out('a split in scalar context') if grep { blessed($_) && $_->operation eq 'Assign' && !( $_->can('targets') && defined $_->targets )
            && blessed( $_->inputs->[0] ) && ( $_->inputs->[0]->can('sigil') ? $_->inputs->[0]->sigil // '$' : '$' ) eq '$' } ( $v->consumers // [] )->@*;
        return '%Array*';
    }
    # A SUB'S ARGUMENT AND RESULT are whatever its callers pass and it returns:
    # T1 types them per call site (add(2,3) Int, though add(0.5,1) is 1.5),
    # so in T2 each is a %Slot, read by its tag.
    return '%Slot' if $b->{fn}{args}{ refaddr($v) } || $op eq 'Parameter' && ( $v->sigil // '$' ) eq '$';
    # AN ARRAY is an %Array of %Slot, by pointer; a count of it an i64, an
    # element a %Slot (it holds what was stored, by its tag).
    # AN ARRAY REFERENCE is a %Slot (tag 6) over an %Array: a scalar.
    return '%Slot' if $op eq 'EntryDef' && $v->metaobject_class;   # a special hash (%SIG): its %Slot
    return $v->sigil eq '@' ? '%Array*' : '%Slot' if $v->is_package_aggregate;   # a hash is its %Slot
    return '%Slot' if $op eq 'ArrayLiteral' && $v->stamp_is('ArrayRef'); # static type
    return '%Slot' if $op eq 'Ref';
    return '%Slot' if $op eq 'Constant' && ( $v->const_type // '' ) eq 'ref';   # `\1`: a reference (const_ref)
    return '%Slot' if $op eq 'PostfixDeref' && ( $v->sigil // '' ) =~ /\A[\$*]\z/;
    return $v->copy ? '%Slot' : '%Array*' if $op eq 'PostfixDeref' && ( $v->sigil // '' ) eq '%';   # (a copy: its own hash; else its pairs)
    return '%Array*' if $op eq 'ArrayLiteral' || $v->is_array_deref || $v->is_my_array || $op eq 'ArgsSource' || $op eq 'ListAppend';
    return '%Slot' if $op eq 'Slice' && defined $v->index_count && _list_slice_scalar($v);   # (`(LIST)[i]` in scalar context: one element)
    return '%Array*' if $op eq 'Slice' || $op eq 'Range';   # a list of its own, made where it is
    return $b->_count_may_be_undef($v) ? '%Slot' : 'i64' if $op eq 'Count';   # (undef, or the count: see array_value)
    # <=> MAY BE UNDEF (a NaN operand): a %Slot where an operand is no integer
    # -- audit 6, U19 (uh35 ua69).
    return '%Slot' if $op eq 'NumCmp' && $v->may_be_undef && grep { $b->type_of($_) !~ /\A(?:i64|i1)\z/ } $b->num_operands($v);
    return '%Slot' if $op eq 'Subscript';
    # A HASH REFERENCE is a %Slot (tag 5) over a %Hash: it is a scalar.
    return '%Slot' if $op eq 'HashLiteral' && $v->stamp_is(qw(HashRef Hash)); # static type
    return '%Slot' if $v->is_my_hash;
    # length of a scalar: undef for undef, so a %Slot; of a string, an i64.
    return ( !$v->inputs->[0]->stamp_is(qw(Array ArrayRef)) && ( $b->type_of($v->inputs->[0]) eq '%Slot'
        # (undef, or what may be: perl's length of undef is undef -- audit 3, N12)
        || $v->inputs->[0]->stamp_name =~ /\A(?:Undef|Maybe\[|Scalar\z|Unknown\z)/ ) ) ? '%Slot' : 'i64' if $op eq 'Length'; # static type
    my $hk = $v->can('kind') ? $v->kind // '' : '';
    return 'i1' if $op eq 'Exists' && $hk =~ /\A(?:hash|array)\z/;
    return '%Slot' if $op eq 'Delete' && $hk eq 'hash';
    return $v->stamp_is('Scalar') ? '%Slot' : '%Array*'   # static type
        if $op eq 'Call' && $v->reads_call_stack;
    # A STRING MADE OF WHAT A %Slot HOLDS may be of characters past 0xFF (tagged
    # utf8), as a %Slot's may be; of any other, bytes.
    return '%Slot' if $op eq 'Call' && ( $v->builtin_kind // '' ) eq 'reversed' && !_is_list($v);
    return '%Slot' if $op eq 'Call' && ( $v->builtin_kind // '' ) eq 'character';   # (past 0xFF one may be tagged utf8)
    return '%Slot' if $op =~ /\A(?:RegexSubst|Transliterate)\z/ && !$v->is_in_place;   # (so may its new string)
    return '%Slot' if $op eq 'Call' && ( $v->builtin_kind // '' ) eq 'joined'
        || ( $op eq 'Concat' || $op eq 'Repeat' && !$v->stamp_is('List') || $op eq 'Coerce' && $v->stamp_is('Str') )   # static type
            && grep { !_glob_name($_) && $b->type_of($_) eq '%Slot' } $v->inputs->@[ 0 .. ( $op eq 'Concat' ? 1 : 0 ) ];
    if ( my $t = builtin_type($v) ) { return $t }
    if ($op eq 'Call' && $v->lists_a_hash) {
        return $v->lists_a_hash eq 'keys' && ( $v->can('want') ? $v->want // '' : '' ) eq 'scalar' ? 'i64' : '%Array*';
    }
    return '%Array*' if $op eq 'Call' && $v->reorders_list
        && $v->stamp_is(qw(Array List));   # static type
    # localtime: its nine fields in a list, its text in scalar context (B::SoN
    # stamps which: `() = localtime` a List, `my $s = localtime` a Scalar).
    return $v->stamp_is(qw(Array List)) ? '%Array*' : '%Str'   # static type
        if $op eq 'Call' && $v->gives_local_time;
    return '%Str' if $op eq 'Call' && ( $v->changes_case || $v->quotes_metacharacters );
    return '%Array*' if $v->is_argv;
    return '%Slot' if $v->is_package_scalar;   # what it holds is what was stored last, anywhere
    return '%Slot*' if $op eq 'MakeCell' || $op eq 'CellParam';   # a captured variable's storage
    return '%Slot' if $op eq 'CellRead' || $op eq 'AnonSub';
    return '%Slot' if $op eq 'Call' && ( $v->dispatch_kind // '' ) eq 'indirect';
    return '%Slot' if $op eq 'NewObject';   # (the object: a hash blessed into its class)
    if ($op eq 'FieldAccess') {
        my (undef, $sg) = $b->field_of($v);
        return $sg eq '@' ? '%Array*' : '%Slot';   # a scalar's value, or a hash's (its %Slot)
    }
    return '%Slot' if $op eq 'EntryDef' && $v->special_scalar;   # (special_scalar)
    return '%Slot' if $op eq 'EntryDef' && $v->metaobject_class && ( $v->sigil // '' ) eq '$';   # (its metaobject's FETCH)
    return '%Slot' if $op eq 'EntryDef' && ( $v->sigil // '' ) eq '$' && ( $v->symbol // '' ) eq 'AUTOLOAD';
    return '%Str' if $op eq 'EntryDef';
    return '%Slot' if $op eq 'LexicalAccess' && $v->is_location;
    return '%Slot' if $op eq 'Increment' || $op eq 'Decrement';
    return '%Slot' if $op eq 'Call' && ( $v->dispatch_kind // '' ) =~ /\A(?:direct|method|dynamic_method)\z/;
    return '%Slot' if $op eq 'Call' && $v->is_tie_builtin;
    return '%Str' if $op eq 'RefType';
    return $b->print_to_handle($v) ? '%Slot' : 'i64' if $op eq 'Print';   # (1, or undef where the handle is not open for writing)
    # -X OF WHAT A %Slot OR A %Str HOLDS is an IV, a UV or an NV by what it
    # holds at run time (-IV_MIN is a UV): through a double it lost the
    # integer. Of an i64, an i64 where T1's intervals prove it an IV (not
    # -IV_MIN); else a %Slot.
    if ( $op eq 'Negate' ) {
        my $t = $b->type_of( $v->inputs->[0] );
        return '%Slot' if $t =~ /\A%(?:Slot|Str)\z/;
        return Chalk::IR::Analysis::Types::int_is_iv($v) ? 'i64' : '%Slot' if $t eq 'i64' || $v->stamp_is('Int');   # static type
    }
    # A UV CONSTANT (past IV_MAX, a UV perl folded) is a %Slot's UV.
    return '%Slot' if $op eq 'Constant' && ( defined _uv_constant($v) || _is_utf8_constant($v) );
    # (a string's buffer: undef where there is no string)
    return '%Slot' if $op eq 'Coerce' && $v->to_bytes;
    # % OF WHAT IS NOT AN i64 (a UV, an NV, a string) is pp_modulo's, at run time.
    return '%Slot' if $op eq 'Modulo' && grep { $b->type_of($_) ne 'i64' } $b->num_operands($v);
    # / OF AN INTEGER THAT MAY BE PAST 2**53 (an i64, what a %Slot holds) may be
    # perl's exact integer quotient (pp_divide), at run time; of a double it is
    # the doubles' (a double is an integer to perl only below 2**53).
    # (an i64 T1's intervals prove within 2**53 in size divides as a double)
    return '%Slot' if $op eq 'Divide' && $b->type_of( ( $b->num_operands($v) )[0] ) ne 'double'
        && !( $b->type_of( ( $b->num_operands($v) )[0] ) eq 'i64' && Chalk::IR::Analysis::Types::int_within( ( $b->num_operands($v) )[0], '-9007199254740992', '9007199254740992' ) );
    # ARITHMETIC ON A %Slot is perl's: Ints stay Ints until they overflow. Done
    # as doubles (T1 may say Num), fact(20) lost its digits.
    return $b->arith_type($v) if $ARITH{$op};
    # NUMIFYING A SCALAR OR A STRING is perl's: an Int stays one, an integer
    # string is parsed whole -- through a double, 9007199254740993 lost its 3.
    return '%Slot' if $op eq 'Coerce' && $v->stamp_is('Num') # static type
        && $b->type_of($v->inputs->[0]) =~ /\A%(?:Slot|Str)\z/;
    return $b->phi_type($v) if $op eq 'Phi';
    # ** IS AN INTEGER where perl's is (an integer to a power, small enough),
    # else a number: which, at run time.
    return '%Slot' if $op eq 'Power';
    # readline IN A LIST: every line left.
    return $v->stamp_is(qw(List Array)) ? '%Array*' : '%Slot'   # static type
        if $op eq 'Call' && ( $v->builtin_kind // '' ) eq 'reads_lines';
    # A BITWISE OP's result is a number, or (perl's choice, on two strings) bytes.
    return '%Slot' if $op =~ /\A(?:BitAnd|BitOr|BitXor|Complement|LeftShift|RightShift)\z/;
    # (LIST) x N: a list.
    return '%Array*' if $op eq 'Repeat' && $v->stamp_is('List');   # static type
    return '%Slot' if $v->stamp_is(qw(Unknown None Void)); # static type (Void: no one reads it)
    if ($op eq 'And' || $op eq 'Or') {
        my %t = map { ( $b->type_of($_) => 1 ) } $v->inputs->@[0, 1];
        return keys %t == 1 ? ( keys %t )[0] : '%Slot';
    }
    if ($op eq 'TernaryExpr') {
        my %t = map { ( $b->type_of($_) => 1 ) } $v->inputs->@[1, 2];
        return keys %t == 1 ? ( keys %t )[0] : '%Slot';
    }
    # A GLOB is a value T2 knows only by its name (a string of it, the type of
    # a reference to it): its slots and its address are the stash's.
    out('a glob read other than as a string, or a reference to it other than by ref (its slots are the stash\'s)')
        if _glob_name($v) || _glob_of($v);
    # A LIST ASSIGNMENT read as a scalar is the count of the list assigned
    # (list_assign makes it); returned, it is by its caller's context: not T2's.
    return 'i64' if $op eq 'Assign' && defined $v->targets
        && !grep { blessed($_) && $_->operation eq 'Return' && grep { blessed($_) && refaddr($_) == refaddr($v) } $_->inputs->@* } ( $v->consumers // [] )->@*;
    my $st = $v->stamp_name; # static type
    return '%Slot' if $st =~ /\AMaybe\[/;
    return '%Slot' if $st =~ /\A(?:Glob|Array|Hash|Code|Scalar)Ref\z/;   # a reference (a handle: of tag 11)
    # (A STRING READ BACK from where one is kept may be tagged utf8: a %Slot)
    return '%Slot' if $st eq 'Str' && $op =~ /\A(?:LexicalAccess|Assign|DefinedOr)\z/;
    return $SCALAR{$st} // out("a value stamped $st ($op)");
}

# arith_type($Add) -> the T2 type of a + - * (pp_add, pp_subtract,
# pp_multiply: two integers -- an NV a whole number below 2**53 is one -- give
# an IV or a UV while the exact result fits one, else an NV):
#   %Slot   an operand a %Slot or a %Str (what it holds decides, at run
#           time); two i64s whose result T1's intervals do not prove an IV;
#           a double perl may read as an integer (1e15 * 10 is the IV
#           10000000000000000, printed whole)
#   i64     two i64s whose result T1's intervals prove an IV: an add i64 is
#           perl's, exactly
#   double  a double and an operand perl never reads as an integer (a
#           constant that is no whole number): the doubles' result is perl's
sub arith_type ($b, $v) {
    my @in = $b->num_operands($v);
    my @t = map { $b->type_of($_) } @in;
    return '%Slot' if grep { $_ ne 'i64' && $_ ne 'double' && $_ ne 'i1' } @t;
    return Chalk::IR::Analysis::Types::int_is_iv($v) ? 'i64' : '%Slot' unless grep { $_ eq 'double' } @t;
    return ( grep { _not_whole_constant($_) } @in ) ? 'double' : '%Slot';
}

# num_operands($op) -> a numeric op's two operands under B::SoN's numeric
# Coerces (to Int, to Num): the op reads each as perl does -- an IV, a UV or
# an NV by what it holds -- where through the Coerce an i64 past 2**53 was
# made a double first, and lost its low bits ((IV_MIN) / -1 printed
# 9.22337203685478e+18 for 9223372036854775808).
sub num_operands ($b, $v) {
    return map {
        my $n = $_;
        $n = $n->inputs->[0] while blessed($n) && $n->operation eq 'Coerce' && $n->stamp_is(qw(Int Num)) && blessed( $n->inputs->[0] );   # static type
        $n
    } $v->inputs->@[0, 1];
}

# _list_slice_scalar($n) -> a list slice B::SoN takes only in scalar
# context: every use of its value a Coerce of a List to a Scalar.
sub _list_slice_scalar ($n) {
    my @u = grep { my $u = $_; blessed($u) && grep { blessed($_) && refaddr($_) == refaddr($n) } $u->inputs->@* } ( $n->consumers // [] )->@*;
    return @u && !grep { $_->operation ne 'Coerce' || ( $_->from_repr // '' ) ne 'List' || ( $_->to_repr // '' ) ne 'Scalar' } @u;
}

# phi_type($Phi) -> a merge's T2 type: its stamp's, except a Str (a Num may
# reach it) or a stamp T1 could not give (a recursive sub's result) -- boxed.
sub phi_type ($b, $phi) {
    return '%Slot' if $b && $b->{fn}{ret_phi} && $b->{fn}{ret_phi}{ refaddr($phi) };   # (a merge returned: see func)
    return '%Slot' if $b && ( $b->{fn}{unread_phi} // {} )->{ refaddr($phi) };
    my $st = $phi->stamp_name; # static type
    # THE LIST A SUB RETURNS, merged from its returns (`return` in one arm, a
    # last value in the other): an array, each arm's value a list of it.
    return '%Array*' if _way_into_returned_list($phi, {});
    # AN EVAL'S VALUE IN LIST CONTEXT, typed a list: the body's list, or the
    # empty one where a die was caught (close_eval). (B::SoN merges nothing
    # else at an eval's join but its memory: a variable the body rebinds it
    # refuses.) One typed a scalar (B::SoN's Maybe[Int] for `my @r = eval
    # { ...; 7 }`) is read as one element by what takes it: refused, its
    # die's empty list is no element.
    if ( ( _eval_want_of($phi) // '' ) eq 'list' ) {
        return '%Array*' if $st =~ /\A(?:List|Array)\z/;   # static type
        out('an eval in list context whose value is typed a scalar (a die gives the empty list)');
    }
    return '%Array*' if _items_of_a_list($phi);
    # A MERGE OF VERSIONS OF ONE ARRAY OR HASH (`@p = ()` in an arm or a
    # loop body; B::SoN's phi of the variable and its new value), or of
    # arrays of their own: the one the way taken holds, by pointer (an
    # array's %Array*, a hash's %Slot) -- a push after the join writes it.
    if ( my $k = $b->agg_versions($phi) ) { return $k eq '@' ? '%Array*' : '%Slot' }
    $st = 'List' if $st !~ /\A(?:Array|List|Hash)\z/ && _is_list($phi);   # (one way a list, one a scalar: B::SoN stamps it Unknown)
    return '%Slot' if $st =~ /\A(?:Str|Unknown|None|Scalar)\z/ || $st =~ /\AMaybe\[/;   # a Maybe: T or undef
    # A LIST A LOOP BUILDS (map, grep): one array, its back edge a ListAppend
    # to it. Another array phi (`@p = ()` in a loop) is not this.
    # AN ARRAY ASSIGNED WHOLE IN EACH ARM of an if (`@e = @in` here, `@e = (...)`
    # there): each arm's a fresh list, the arm taken's at the join. (In a loop
    # a list made in the body would be made again each pass: not this.)
    if ($st =~ /\A(?:Array|List)\z/) {
        return '%Array*' if grep { blessed($_) && $_->operation eq 'ListAppend' } $phi->inputs->@*;
        # A MERGE (not a loop's) OF FRESH ARRAYS: list literals, copies of a deref.
        # (and of B::SoN's AliasList and the list a grep's loop builds: a ?: of
        # an array and a grep a foreach walks, each arm's element scalars)
        # (and a call in list context -- its list a fresh array, ret's copy --
        # or a merge, not a loop's, of such: `$a ? $t->($n) : $b ? @$in : ()`,
        # WireReads.pm)
        my ( $merge, $fresh );
        $fresh = sub ($n, $d) {
            blessed($n) && ( $n->operation eq 'ArrayLiteral' && $n->stamp_is('Array')   # static type
                || $n->operation eq 'PostfixDeref' && $n->is_array_deref && $n->copy
                || $n->operation eq 'AliasList'
                || $n->operation eq 'Call' && $n->is_sub_call && ( ( $n->can('want') ? $n->want : undef ) // '' ) eq 'list'
                || $n->operation eq 'Phi' && grep( { blessed($_) && $_->operation eq 'ListAppend' } $n->inputs->@* )
                || $n->operation eq 'Phi' && !$n->memory && $d < 4 && $merge->( $n, $d + 1 )
                || $n->operation eq 'TernaryExpr' && $d < 4 && !grep( { !$fresh->( $_, $d + 1 ) } $n->inputs->@[ 1, 2 ] )
                # (one scalar -- `( $in->[0] )` -- a list of one: as_list's new array)
                || !_is_list($n) && $b->type_of($n) ne '%Array*' );
        };
        $merge = sub ($p, $d) { !( blessed( $p->region ) && $p->region->operation eq 'Loop' ) && !grep { !$fresh->( $_, $d ) } $p->inputs->@* };
        my $ok = ( grep { blessed($_) && _is_list($_) } $phi->inputs->@* ) && $merge->( $phi, 0 );
        undef $_ for $merge, $fresh;   # (closures holding each other: freed)
        return '%Array*' if $ok;
        # A `my` ARRAY WHOLE-ASSIGNED IN AN ARM (`@a = sort @a` in one): each
        # way in a fresh array of its own, or the variable itself. Fresh ones
        # only: the join picks one (none is another variable's, which a later
        # push would write too). With the variable: each fresh one is copied
        # into it at its arm's end, and the join is the variable -- perl's
        # whole assign, in place.
        my %pad;
        if (_fresh_arrays($phi, {}, \%pad) && keys %pad <= 1) {
            ( $b->{fn}{phi_store}{ refaddr($phi) } ) = values %pad;
            return '%Array*';
        }
        # A MERGE OF SCALARS B::SoN STAMPED A LIST: each way one value -- a
        # call perl made in scalar context (a list-giving sub's count), a
        # negation (`$place->($n) && !$g->(...)`, WireReads.pm), and where it
        # is only tested a list assign: its count (`$c && ( my ($x) = f() )`)
        my $tested = !grep { blessed($_) && $_->operation ne 'If' } ( $phi->consumers // [] )->@*;
        return '%Slot' unless grep { !blessed($_) || _is_list($_) && !( $_->operation eq 'Call' && _scalar_call($_) )
            && !( $tested && $_->operation eq 'Assign' && defined $_->targets ) } $phi->inputs->@*;
        # A LIST OR A SCALAR BY ITS ARM, that only what takes a list at once
        # does (`my @i = $f->($n) ? $n->inputs->@* : ($n)`): a run of their
        # items, as in a list written out.
        return '%Array*' if $b->{fn}{items_phi}{ refaddr($phi) } //= _items_of_a_list( $phi, 1 );
        out("a phi stamped $st");
    }
    return $b->number_phi_type( $phi, $st ) if $st eq 'Int' || $st eq 'Num';
    # A MERGE OF REFERENCES (`return [0, 0] if $x; return [$a, $b]`): each way
    # in one value, a reference (a merge among them typed by this rule itself).
    return '%Slot' if $st =~ /\A(?:Array|Hash|Code)?Ref\z/   # static type
        && !grep { !blessed($_) || _is_list($_) || $_->operation ne 'Phi' && $b->type_of($_) ne '%Slot' } $phi->inputs->@*;
    return $SCALAR{$st} // out("a phi stamped $st");
}

# _way_into_returned_list($Phi) -> the list a sub returns (B::SoN's
# Return(list, scalar)), or a merge, stamped a list, each of whose uses is a
# way into one: the bare returns of nested arms merged arm by arm (`return
# unless ...; if (...) { return }`), each way's value a list of it.
sub _way_into_returned_list ($phi, $seen) {
    return 0 if $seen->{ refaddr($phi) }++;
    my @uses = grep { blessed($_) } ( $phi->consumers // [] )->@*;
    return 1 if grep { $_->operation eq 'Return' && $_->inputs->@* == 2 && refaddr( $_->inputs->[0] ) == refaddr($phi) } @uses;
    return 0 unless $phi->stamp_is(qw(List Array)) && !$phi->memory && @uses;   # static type
    return !grep { !( $_->operation eq 'Phi' && !$_->memory && _way_into_returned_list($_, $seen) ) } @uses;
}

# number_phi_type($Phi, $stamp) -> a merge of numbers' T2 type. Of Ints: an
# i64 where T1's intervals prove it an IV, or where every way in is an i64
# (or a truth) -- else a %Slot: a way in may be a UV or an NV (an i64 wrapped
# it). Of Nums: a %Slot where a way in is one (an integer perl keeps -- 1e15
# * 10 -- a double printed as a number), else a double. (settle_types found which.)
sub number_phi_type ($b, $phi, $st) {
    my $wide = $phi->shape('wide') // ( $b->{guessed} ? 0 : out('a merge of numbers of a graph not settled') );
    return $wide ? '%Slot' : $SCALAR{$st};
}

sub _wide_way_in ($b, $phi) {
    my @in = grep { blessed($_) } $phi->inputs->@*;
    return scalar grep { $b->type_of($_) =~ /\A%(?:Slot|Str)\z/ } @in if $phi->stamp_is('Num');
    return !Chalk::IR::Analysis::Types::int_is_iv($phi) && scalar grep { $b->type_of($_) !~ /\A(?:i64|i1)\z/ } @in;
}

# _eval_want_of($Phi) -> the context of the eval whose value $Phi is (B::SoN's
# eval_want: undef for scalar or void, 'list', or 'scalar' in a sub's copy for
# a scalar call), or undef for a phi at no eval's join.
sub _eval_want_of ($phi) {
    my $r = $phi->region;
    return undef unless blessed($r) && $r->operation eq 'Region' && defined $r->eval_entry && !$phi->memory;
    return $r->eval_want;
}

# agg_versions($Phi) -> '@' or '%' where each way into the merge is, through
# merges and choices, an array (or each a hash) that is a version of one
# `my` variable of this function -- the variable itself, a new value of it
# (`@p = ()`) -- or one of its own (a list literal, a copy of a deref, a
# list a loop builds), or an array through a reference (the merge is that
# array, as the deref is); else undef. No way in is another variable's: a
# write after the join writes only what the way taken held. (Not where
# _fresh_arrays places an array merge in its variable: its join copies.)
sub agg_versions ($b, $phi) {
    # (a list a loop builds: phi_type's own)
    return undef if $phi->stamp_is(qw(Array List)) && grep { blessed($_) && $_->operation eq 'ListAppend' } $phi->inputs->@*;   # static type
    my $pad = {};
    return undef if blessed( $phi->region ) && $phi->region->operation eq 'Region'
        && _fresh_arrays($phi, {}, $pad) && keys %$pad <= 1 && $phi->stamp_is(qw(Array List));   # static type
    my (%kind, %var, @phis, $alias);
    my %seen;
    my @q = ($phi);
    while ( defined( my $n = shift @q ) ) {
        return undef unless blessed($n);
        next if $seen{ refaddr($n) }++;
        my $op = $n->operation;
        my $st = $n->stamp_name;   # static type
        if ( $op eq 'Phi' ) { return undef if $n->memory; push @phis, $n; push @q, $n->inputs->@*; next }
        if ( $op eq 'TernaryExpr' && $st =~ /\A(?:Array|List)\z/ ) { push @q, $n->inputs->@[1, 2]; next }
        if ( $op eq 'LexicalAccess' && !$n->shared && !( $n->can('file') && $n->file ) && ( $n->is_my_array || $n->is_my_hash ) ) {
            $var{ $n->name . '#' . ( $n->can('targ') ? $n->targ // '' : '' ) } = 1;
            $kind{ $n->sigil } = 1;
            next;
        }
        if ( $op eq 'ArrayLiteral' && $st eq 'Array' || $op eq 'ListAppend' || $op eq 'PostfixDeref' && $n->is_array_deref ) {
            $kind{'@'} = 1;
            $alias = 1 if $op eq 'PostfixDeref' && !$n->copy;
            next;
        }
        if ( $op eq 'HashLiteral' && $st eq 'Hash' || $op eq 'PostfixDeref' && ( $n->sigil // '' ) eq '%' && $n->copy ) { $kind{'%'} = 1; next }
        # (a builtin's list -- `@r = sort ...` -- a list of its own, as a list literal is)
        if ( $op eq 'Call' && $n->is_builtin && $n->returns_a_list && $st =~ /\A(?:Array|List)\z/ ) { $kind{'@'} = 1; next }
        return undef;
    }
    return undef unless keys %kind == 1 && keys %var <= 1;
    # (AN ARRAY THROUGH A REFERENCE, the deref's own array: a merge of it is
    # read only -- one written after the join would write that array, or a
    # variable's: not this)
    return undef if $alias && grep { _written($_) } @phis;
    # WRITTEN IN PLACE THROUGH A REFERENCE TO A MERGE (`\@p`, `\$p[0]` where
    # @p is the loop's merge of it): nothing orders a read after a write
    # through it. Refused by name. (A push, splice, shift ... onto the merge
    # takes the memory it runs at and is the version after: B::SoN orders a
    # count after it, pvm c140.)
    out('a write in place to a merge of versions of an array or hash (B::SoN orders no read after it)')
        if grep { _written_off_memory($_) } @phis;
    return ( keys %kind )[0];
}

# _written_off_memory($n) -> some write in place of the aggregate $n is
# on no memory chain: a reference taken to it or an element -- written
# through that, nothing orders a read. (A store to an element is on the
# chain, as is a builtin that changes the array it is given first: B::SoN
# gives each the memory it runs at.) Nor where every read of it says the
# version it is at (a foreach over a grep's list: its elements, by alias).
sub _written_off_memory ($n) {
    my $is = sub ($x) { blessed($x) && refaddr($x) == refaddr($n) };
    my @use = grep { blessed($_) } ( $n->consumers // [] )->@*;
    # (an element whose place alone is taken is no read; a merge's own reads are asked of it)
    # (nor is a reference to it, its address, nor a builtin that changes it, on the chain)
    return 0 unless grep { !( $_->operation =~ /\A(?:Subscript|Exists|Count|PostfixDeref)\z/ && blessed( $_->mem_in ) || $_->operation =~ /\A(?:ListAppend|Phi|Ref)\z/
        || $_->operation eq 'Call' && $_->mutates_array && $is->( $_->inputs->[0] )
        || $_->operation eq 'Subscript' && !grep { blessed($_) && $_->operation ne 'Ref' } ( $_->consumers // [] )->@* ) } @use;
    for my $c (@use) {
        my $op = $c->operation;
        return 1 if $op eq 'Ref' && $is->( $c->inputs->[0] ) && !_only_returned($c);
        return 1 if $op eq 'Subscript' && $is->( $c->inputs->[0] )
            && grep { blessed($_) && $_->operation eq 'Ref' && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($c) } ( $c->consumers // [] )->@*;
    }
    return 0;
}

# _only_returned($Ref) -> true where the reference is what its sub returns, or
# is stored as the sub's last act (`return $made{$k} = \%w`): what writes
# through it runs when every read of the sub's has been.
sub _only_returned ($r) {
    my @use = grep { blessed($_) } ( $r->consumers // [] )->@*;
    return @use && !grep { !( $_->operation eq 'Return' || $_->operation eq 'Assign' && _last_act($_)
        || $_->operation eq 'Phi' && !$_->memory && blessed( $_->region ) && $_->region->operation eq 'Region' && _only_returned($_) ) } @use;
}

# _last_act($n) -> true where nothing but the sub's return follows $n: a Return
# after it, or the join of the ways that return.
sub _last_act ($n) {
    my @next = grep { blessed($_) && ( $_->operation eq 'Region' || blessed( $_->control_in ) && refaddr( $_->control_in ) == refaddr($n) ) } ( $n->consumers // [] )->@*;
    return @next && !grep { !( $_->operation eq 'Return' || $_->operation eq 'Region' && _last_act($_) ) } @next;
}

# _written($n) -> some node writes the aggregate $n in place: a builtin that
# changes the array it is given first, a store to (or a delete of) an element.
sub _written ($n) {
    my $is = sub ($x) { blessed($x) && refaddr($x) == refaddr($n) };
    for my $c (grep { blessed($_) } ( $n->consumers // [] )->@*) {
        my $op = $c->operation;
        return 1 if $op eq 'Call' && $c->mutates_array && $is->( $c->inputs->[0] );
        return 1 if $op =~ /\A(?:Assign|CompoundAssign|Delete)\z/ && $is->( $c->inputs->[0] );
        return 1 if $op eq 'Subscript' && $is->( $c->inputs->[0] )
            && grep { blessed($_) && $_->operation =~ /\A(?:Assign|CompoundAssign|Delete|Ref)\z/ && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($c) } ( $c->consumers // [] )->@*;
    }
    return 0;
}

# _fresh_arrays($Phi, $seen, \%pad) -> true for a merge (not a loop's) each of
# whose ways in is a fresh array -- a list literal made into one -- or a `my`
# array (put in %pad by name), or such a merge.
sub _fresh_arrays ($phi, $seen, $pad) {
    return 1 if $seen->{ refaddr($phi) }++;
    return 0 unless blessed( $phi->region ) && $phi->region->operation eq 'Region';
    for my $in ($phi->inputs->@*) {
        return 0 unless blessed($in);
        next if $in->operation eq 'ArrayLiteral' && $in->stamp_is('Array');   # static type
        next if $in->operation eq 'PostfixDeref' && $in->is_array_deref && $in->copy;   # (a copy of a deref)
        next if $in->operation eq 'Phi' && _fresh_arrays($in, $seen, $pad);
        # (a sub's list: a fresh array, the call's in list context)
        next if $in->operation eq 'Call' && $in->is_sub_call && _list_use($in);
        if ( $in->operation eq 'LexicalAccess' && $in->is_my_array && !$in->shared && !( $in->can('file') && $in->file ) ) {
            $pad->{ $in->name . '#' . ( $in->can('targ') ? $in->targ // '' : '' ) } = $in;
            next;
        }
        return 0;
    }
    return 1;
}

# _items_of_a_list($Phi) -> true for a merge (not a loop's) of lists that only
# lists written out hold (`(($c ? @$r : ()), g())`): a run of their items.
# (With $any: or that whatever takes a list at once does -- a `my` array made
# of it, a call, a list assign; or a List, no variable's, that a loop only
# counts and reads by index; not one written in place.)
sub _items_of_a_list ($phi, $any = 0) {
    my @uses = grep { blessed($_) } ( $phi->consumers // [] )->@*;
    return ( $phi->stamp_is(qw(List Array)) || $any ) && @uses   # static type
        && !( blessed( $phi->region ) && $phi->region->operation eq 'Loop' )
        && !grep { !( $_->operation eq 'ArrayLiteral' && ( $any || !defined $_->symbol )
            || $any && ( $_->operation =~ /\A(?:HashLiteral|Print)\z/
                || $phi->stamp_is('List') && ( $_->operation eq 'Count' || $_->operation eq 'Subscript' && _only_read($_) )   # static type
                # (what a map's block gives for one item)
                || $_->operation eq 'ListAppend' && ( $_->collector // '' ) eq 'map' && !_at_first( $_, $phi )
                || $_->operation eq 'Coerce' && !grep( { blessed($_) && $_->operation ne 'Print' } ( $_->consumers // [] )->@* )
                || $_->operation eq 'Assign' && defined $_->targets && !_at_first( $_, $phi )
                || $_->operation eq 'Call' && !_at_first( $_, $phi ) || $_->operation eq 'Call' && $_->is_sub_call && ( $_->dispatch_kind // '' ) eq 'direct' ) ) } @uses;
}

# _only_read($n) -> true where no use of the element $n stores it or refers
# to it, but to bind $_ to it (its items are aliases: items_now).
sub _only_read ($n) {
    return !grep { blessed($_) && $_->operation =~ /\A(?:Assign|CompoundAssign|Increment|Decrement|Ref|Lvalue|LocalAlias|MakeCell|AliasList)\z/ && _at_first( $_, $n )
        && !( $_->operation eq 'Ref' && !grep { blessed($_) && $_->operation ne 'LocalAlias' } ( $_->consumers // [] )->@* ) } ( $n->consumers // [] )->@*;
}

# _at_first($n, $v) -> $v is $n's first operand: an array a builtin changes, a
# method's invocant, a list assign's target.
sub _at_first ( $n, $v ) { return blessed( $n->inputs->[0] ) && refaddr( $n->inputs->[0] ) == refaddr($v) ? 1 : 0 }

# phi_input($Phi, $in, $ty) -> the value a merge takes from one way in, made
# at that way's end: an array's list (a `my` array's merge: copied into it).
sub phi_input ($b, $p, $in, $ty) {
    if ( my $want = ( $b->{fn}{ret_phi} // {} )->{ refaddr($p) } ) { return $b->ret_way($want, $in) }
    return $b->emit(op => 'Undef', type => '%Slot') if ( $b->{fn}{unread_phi} // {} )->{ refaddr($p) };
    local $b->{fn}{carrying} = blessed($in) && ( $b->{fn}{carried} // {} )->{ refaddr($in) };   # (carried_capture)
    return $b->as($b->value($in), $ty) unless $ty eq '%Array*';
    # (AN EVAL'S VALUE IS OF COPIES, made as it is left: `(eval { $x }, c())`,
    # c storing $x)
    if ( ( _eval_want_of($p) // '' ) eq 'list' ) {
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->as_list($in) ]);
        return $copy;
    }
    # (its items as they stand, aliased, as perl's stack has them: the array
    # itself would be seen as a later item's call leaves it)
    return $b->items_now($in) if _items_of_a_list($p) || $b->{fn}{items_phi}{ refaddr($p) };
    my $pad = ( $b->{fn}{phi_store} // {} )->{ refaddr($p) } or return $b->as_list($in);
    my $var = $b->array_var($pad);
    my $l = $b->as_list($in);
    $b->emit(op => 'AAssign', type => 'void', inputs => [ $var, $l ]) unless refaddr($l) == refaddr($var);
    return $var;
}

1;
