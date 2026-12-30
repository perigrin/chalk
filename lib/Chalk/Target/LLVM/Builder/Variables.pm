# ABOUTME: The LLVM builder's variables kept in memory: their slots, stores into them,
# ABOUTME: and the reads a store must not overtake (methods of Chalk::Target::LLVM::Builder).
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Builder;


# deref_at($deref) -> { msg, id }: " at FILE line N.\n", for its die.
sub deref_at ($b, $v) {
    my $msg = " at " . ( $v->can('file') && $v->file // '-' ) . " line " . ( $v->can('line') && $v->line // 0 ) . ".\n";
    $b->{strs}{$msg} //= scalar keys $b->{strs}->%*;
    my $pk = ( $v->can('package') ? $v->package : undef ) // 'main';
    $b->{strs}{$pk} //= scalar keys $b->{strs}->%*;
    return { msg => $msg, id => $b->{strs}{$msg}, pk => $pk, pkid => $b->{strs}{$pk} };
}


# _ctl_reach($ctl) -> { refaddr => 1 } of the control $ctl goes on to (as
# Region::reached_by walks it): the Regions it feeds, what they head, the
# arms of an If or a Loop it comes to.
sub _ctl_reach ($ctl) {
    my (%seen, @q);
    @q = ($ctl);
    while (defined(my $n = shift @q)) {
        next if $seen{ refaddr($n) }++;
        push @q, grep { blessed($_) && ( $_->operation eq 'Region'
                        || ( $_->can('control_in') && blessed($_->control_in) && refaddr($_->control_in) == refaddr($n) )
                        || $_->operation eq 'Proj' && $n->operation =~ /\A(?:If|Loop)\z/ && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($n) ) }
            ( $n->consumers // [] )->@*;
    }
    return \%seen;
}

# schedule(): each read that cannot wait for its first use, by the point it is
# made at; make_due($point): those, made.
sub schedule ($b) {
    my $s = Chalk::Target::LLVM::Schedule->new( nodes => $b->{fn}{own_nodes} );
    $b->{fn}{schedule} = $s;
    $b->{fn}{due} = $s->made_early;
    out("a read with no place it may be made: $_->[1] (${\ $_->[0]->operation})") for $s->unplaced;
    return;
}
# (THOSE THAT CANNOT DIE FIRST, alone where $safe: an eval may open here)
sub make_due ($b, $point, $safe = 0) {
    # (one that dies takes the way out of the statement it is read for: the next)
    my ($next) = $point->operation eq 'If' ? $point : $point->successors;
    local $b->{fn}{stmt} = $next // $b->{fn}{stmt};
    # (a read that one arm makes has its type there only: it is checked where that arm uses it)
    local $b->{check_types} = $b->{check_types} && $point->operation ne 'If';

    $b->settle_read($_) for grep { !$b->{fn}{memo}{ refaddr($_) } } map { ( $_->{ refaddr($point) } // [] )->@* } $b->{fn}{due}->@[ 0 .. ( $safe ? 0 : 1 ) ];
    return;
}

# settle_read($n): $n made here, before what may change what it reads. A list
# is its elements as they stand, aliased, as perl's stack has them: a later
# item's call may push onto the array.
sub settle_read ($b, $n) {
    return $b->bind_list($n) if $n->binds_a_list;
    return $b->regex_split($n) if $n->operation eq 'Call' && $n->splits_a_string;
    local $b->{fn}{snapshot} = refaddr($n);
    my $list = $n->operation eq 'TernaryExpr' && _is_list($n);
    return $b->value($n) unless $list
        || $n->operation eq 'PostfixDeref' && $n->is_array_deref && !grep { blessed($_) && !( $_->operation eq 'ArrayLiteral' && !defined $_->symbol ) } $n->consumers->@*;
    # ('list:' is the list's value, whoever made it, a copy too; 'items:' its aliases)
    $b->{fn}{memo}{ $_ . refaddr($n) } = $b->items_now($n) for $list ? 'items:' : '';
    $b->{fn}{memo}{ 'list:' . refaddr($n) } = $b->{fn}{memo}{ 'items:' . refaddr($n) } if $list;
}

# items_now($n) -> a list of an alias of each item $n is, in list context.
sub items_now ($b, $n) {
    return $b->args_array($n) unless _is_list($n) || $n->operation eq 'TernaryExpr';
    my $a = $b->emit(op => 'NewArgs', type => '%Array*');
    $b->emit(op => 'AAppendAlias', type => 'void', inputs => [ $a, $b->alias_list($n) ]);
    return $a;
}

# A `my` VARIABLE KEPT IN MEMORY (B::SoN's location: passed to a sub, written
# in a loop around a call) is an alloca'd %Slot in its function's entry,
# undef until stored. Only a plain scalar `my` of this function.
# _own_shared($pad) -> true for a variable B::SoN shares that is this function's
# own: not the file's, in a function that is no closure and makes none -- one
# its sort comparator reads (the sort hands it over: @t2_cmp_env).
sub _own_shared ($b, $pad) {
    return !( $pad->can('file') && $pad->file ) && !$b->{fn}{env}
        && !grep { $_->operation eq 'AnonSub' } +($b->{fn}{own_nodes} // [])->@*;
}

# _makes_cell_of($pad) -> true where a MakeCell of this function captures $pad:
# the closure's maker owns the variable (location's rule for a scalar).
sub _makes_cell_of ($b, $pad) {
    return scalar grep { $_->operation eq 'MakeCell' && ( $_->cell_name // '' ) eq $pad->name } +($b->{fn}{own_nodes} // [])->@*;
}

sub location ($b, $pad) {
    # (in a sort comparator, a variable of the sub sorting: its cell, from the env)
    if (blessed($pad) && defined( my $i = ( $b->{cmp_env} // {} )->{ refaddr($pad) } )) {
        my $s = $b->emit(op => 'CmpEnv', type => '%Slot', attr => { index => $i });
        return $b->emit(op => 'SCell', type => '%Slot*', inputs => [$s]);
    }
    # A FILE LEXICAL SHARED WITH A NAMED SUB (B::SoN's shared, and no MakeCell
    # here owns it): one variable for the whole program -- the file's scope
    # runs once -- so one global, by its name (B::SoN spells a second `my` of
    # one name apart: `c__2`). The program and each sub reach the same one.
    # shortcut: a file lexical made anew in a loop is one variable here; refuse if a program needs it.
    if (blessed($pad) && $pad->operation eq 'LexicalAccess' && $pad->can('file') && $pad->file && $pad->is_location
            && ( $pad->sigil // '$' ) eq '$') {
        return $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named( $pad->global_key ) });
    }
    out('a variable that is not a `my` scalar kept here (' . ( blessed($pad) ? $pad->operation . ' ' . ( $pad->can('sigil') ? $pad->sigil // '' : '' )
        . ( $pad->can('symbol') ? $pad->symbol // '' : '' ) . ( $pad->can('shared') && $pad->shared ? ' shared' : '' )
        . ( $pad->can('is_location') && !$pad->is_location ? ' not-location' : '' ) : 'none' ) . ')')
        unless blessed($pad) && $pad->operation eq 'LexicalAccess' && $pad->is_location
        && ( $pad->sigil // '$' ) eq '$'
        # A SHARED VARIABLE is this function's only where a MakeCell here
        # captures it (it owns it); a named sub's view of an outer `my` is not
        # (its own cell would be another variable: 3 wrong answers).
        && ( !$pad->shared || ( grep { $_->operation eq 'MakeCell' && ( $_->cell_name // '' ) eq $pad->name } +($b->{fn}{own_nodes} // [])->@* ) || $b->_own_shared($pad) );
    my $key = $pad->name . '#' . ( $pad->can('targ') ? $pad->targ // '' : '' );
    return $b->fresh_cell($pad, $key) if $b->fresh_var($pad);
    return $b->{fn}{locs}{$key} //= do {
        # A VARIABLE A CLOSURE CAPTURES (shared) lives on the heap -- made at
        # its function's entry, fresh each call -- so a closure outliving the
        # call still holds it; the maker and the closure share it.
        # (captured: marked shared, or named by a MakeCell here -- `my ($k) = @_`
        # captured was not marked, and its closure read freed stack: "0 0")
        my $captured = $pad->shared || grep { $_->operation eq 'MakeCell' && ( $_->cell_name // '' ) eq $pad->name } +($b->{fn}{own_nodes} // [])->@*;
        # (REFERENCED -- `\$x` -- it outlives the call too)
        # (an LVALUE reference -- `\substr($x, ...)` -- names it through its substr)
        $captured ||= grep { $_->operation eq 'Ref' && grep { blessed($_) && $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' && ( $_->symbol // '' ) eq ( $pad->symbol // '' ) } ( $_->inputs->@*, $_->lvalue_variable // () ) } +($b->{fn}{own_nodes} // [])->@*;
        my $p = Chalk::Target::LLVM::Node::_n(op => ( $captured ? 'HeapCell' : 'Alloca' ), type => '%Slot*', attr => { name => $pad->name });
        unshift $b->{fn}{blocks}[0]{nodes}->@*, $p;
        $p;
    };
}

# fresh_var($pad) -> a `my` scalar of this function a reference is taken to
# that B::SoN says is made anew each pass (Ref's fresh_each_pass: `for (...)
# { my $x = $_; push @l, \$x }`), not a closure's: each pass's is a cell
# of its own (fresh_cell). Or one a call is handed as a place B::SoN says is
# made anew each pass (LexicalAccess fresh_each_pass: the callee may keep
# `\$_[0]`, `3,3,3` for perl's `1,2,3`).
sub fresh_var ($b, $pad) {
    # (AN ARRAY OR HASH: one captured by a closure made each pass. Not a file's,
    # one global by its name)
    return 0 unless blessed($pad) && $pad->operation eq 'LexicalAccess' && !( ( $pad->sigil // '' ) eq '$' ? $pad->shared : $pad->file );
    return $b->{fn}{fresh_vars}{ $pad->name } //= scalar grep {
        $_->operation eq 'Ref' && $_->fresh_each_pass && do { my $t = $_->lvalue_variable // $_->inputs->[0]; blessed($t) && $t->operation eq 'LexicalAccess'
            && ( $t->name // '' ) eq $pad->name }
        || $_->operation eq 'LexicalAccess' && $_->fresh_each_pass && ( $_->name // '' ) eq $pad->name
        # (or captured, by a closure made each pass: its cell is the pass's own)
        || $_->operation eq 'MakeCell' && $_->fresh_each_pass && ( $_->cell_name // '' ) eq $pad->name
    } +($b->{fn}{own_nodes} // [])->@*;
}

# new_pass -> what a loop about to be walked keeps of its pass: the variables
# made anew in it (fresh_cell), its header's, its body's and its latch's.
sub new_pass ($b) {
    return { depth => ( $b->{fn}{depth} // 0 ) + 1, arms => scalar( ( $b->{fn}{arms} // [] )->@* ), made => {}, outer => $b->{fn}{fresh_pass} };
}

# fresh_cell($pad, $key) -> the cell of a fresh_var this pass: made where the
# pass first reaches it (its `my`), on the heap -- a reference to it
# outlives the pass -- and held in a slot of the function (a %Slot holding a
# reference to it, made at its entry) for the rest of the pass. First reached
# other than in the body of a loop T2 walks (an arm in it), refused. An array's
# or a hash's holds a reference to it, empty as the pass begins.
sub fresh_cell ($b, $pad, $key) {
    my $holder = $b->{fn}{locs}{"fresh:$key"} //= do {
        my $p = Chalk::Target::LLVM::Node::_n(op => 'Alloca', type => '%Slot*', attr => { name => $pad->name . ' (each pass)' });
        unshift $b->{fn}{blocks}[0]{nodes}->@*, $p;
        $p;
    };
    my $pass = $b->{fn}{fresh_pass};
    out('a variable made anew each pass first reached outside a loop\'s body') unless $pass;
    # (made by an enclosing loop's pass: an inner loop refers to that one --
    # its own pass made a cell nothing stored, ",,," for "1,1,2,2")
    # (MADE IN AN ARM -- after `next if ...`, in an if's block -- each use must
    # be in that arm too: a pass that skipped it holds an older pass's cell.
    # The arms it was made in are remembered, by identity, and a use outside
    # them refused: `my $x = 1 if $c; ... \$x`)
    my $arms = $b->{fn}{arms} // [];
    my $made;
    for ( my $p = $pass; $p && !$made; $p = $p->{outer} ) { $made = $p->{made}{$key} }
    if ($made) {
        out('a variable made anew each pass, made in an arm, used outside it')
            if @$made > @$arms || grep { refaddr( $made->[$_] ) != refaddr( $arms->[$_] ) } 0 .. $#$made;
    }
    else {
        out('a variable made anew each pass first reached in an inner loop')
            unless ( $b->{fn}{depth} // 0 ) - $pass->{depth} == @$arms - $pass->{arms};
        my $cell = $b->emit(op => 'NewCell', type => '%Slot*', attr => { name => $pad->name });
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->emit(op => 'SRef', type => '%Slot', inputs => [$cell]), $holder ]);
        my $sigil = $pad->sigil // '$';
        $b->emit(op => 'Store', type => 'void', inputs => [ $sigil eq '%' ? $b->emit(op => 'HNew', type => '%Slot')
            : $b->emit(op => 'ARef', type => '%Slot', inputs => [ $b->emit(op => 'NewArray', type => '%Array*') ]), $cell ]) if $sigil ne '$';
        $pass->{made}{$key} = [@$arms];
    }
    return $b->emit(op => 'SCell', type => '%Slot*', inputs => [ $b->emit(op => 'Load', type => '%Slot', inputs => [$holder]) ]);
}


# find_unversioned(@nodes): the package scalars and fields read at no one
# memory version, refused where they are read.
sub find_unversioned ($b, @nodes) {
    # A PACKAGE SCALAR READ WITH NO VERSION: B::SoN reads a write's target
    # node (`$x += 1` reads the node it writes). One write: the read is at that
    # write's memory. Several (local's save, store, restore): no one version --
    # refused where it is read. None: the function's starting memory.
    for my $n (grep { ( $_->is_package_scalar || $_->operation eq 'FieldAccess' ) && !blessed( $_->mem_in ) } @nodes) {
        my @w = grep { $_->operation =~ /\A(?:EntryWrite|Assign)\z/ && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($n) }
            ( $n->consumers // [] )->@*;
        my %seen; @w = grep { !$seen{ refaddr($_) }++ } @w;
        $b->{unversioned}{ refaddr($n) } = 1 if @w > 1;
    }
}

# assign($Assign): a store of one value into a variable kept in memory.
sub assign ($b, $s) {
    return $b->list_assign($s) if $s->can('targets') && defined $s->targets;
    my ($target, $v) = $s->inputs->@[0, 1];
    out('a local') if $s->can('local') && $s->local && !( blessed($target) && $target->operation eq 'Subscript' && ( $target->kind // '' ) eq 'hash' );
    if ( blessed($target) && $target->operation eq 'Subscript' ) {
        $b->element_store( $target, $v, $s );
        return $b->pos_reset($target);
    }
    # $$r = v: into the variable r refers to; perl's die where r is none.
    if (blessed($target) && $target->operation eq 'PostfixDeref' && ( $target->sigil // '' ) eq '$') {
        my $r = $b->as($b->value($target->inputs->[0]), '%Slot');
        my $val = $b->as($b->value($v), '%Slot');
        $b->emit(op => 'SStore', type => 'void', inputs => [ $r, $val ],
            attr => { strict => ( $target->can('strict') && $target->strict ? 1 : 0 ), $b->deref_at($target)->%* });
        # (A DEREF THAT STOOD AS ITS OWN STATEMENT -- pinned, its die its own
        # way out, audit 8 R2 -- was this reference's check: the store, through
        # the same cell lookup, cannot die after it)
        $b->after_call unless exists $b->{fn}{at}{ refaddr($target) };
        $b->pos_reset($target);
        return;
    }
    if (blessed($target) && $target->operation eq 'FieldAccess') {
        return $b->store_field( $target, $b->as($b->value($v), '%Slot') );
    }
    # A WHOLE AGGREGATE STORED INTO ITS CONTAINER (B::SoN, for a tied one): in
    # place -- CLEAR and STOREs on a tie, else cleared and refilled -- the list
    # its inputs, in order; one not written out (`@q = map ...`) is one input.
    my $slot = blessed($target) && $target->operation eq 'LexicalAccess' && ( $target->sigil // '' ) =~ /\A[\@%]\z/;
    my $written = blessed($v) && $v->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/;
    if ($slot && blessed($v) || blessed($target) && $written && $target->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/) {
        my $h = $target->operation eq 'HashLiteral' || ( $target->can('sigil') && ( $target->sigil // '' ) eq '%' );
        my $list = $b->emit(op => 'NewArray', type => '%Array*');
        my @items = $written ? $v->inputs->@* : ($v);
        for my $e (grep { blessed($_) } @items) {
            if (!$written || _is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $b->array_of($e) ]) }
            else { $b->emit(op => 'APush', type => 'void', inputs => [ $list, $b->as($b->value($e), '%Slot') ]) }
        }
        $b->emit(op => $h ? 'HAssign' : 'AAssign', type => 'void', inputs => [ $h ? $b->hash_of($target) : $b->array_of($target), $list ]);
        return;
    }
    # pos($s) = N: where its next m//g starts
    if (blessed($target) && $target->operation eq 'Call' && $target->gives_match_offset) {
        my ( $pc, $zc ) = $b->pos_cells( $target->inputs->[0] );
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->as($b->value($v), '%Slot'), $pc ]);
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->emit(op => 'Undef', type => '%Slot'), $zc ]);
        return;
    }
    return $b->lvalue_sub_store($target, $v) if blessed($target) && $target->operation eq 'Call' && ( $target->dispatch_kind // '' ) eq 'direct';
    my $ptr = $b->location($target);
    my $val = $b->as($b->value($v), '%Slot');
    $b->emit(op => 'Store', type => 'void', inputs => [ $val, $ptr ]);
    $b->pos_reset($target);
}

# lvalue_sub_store($Call, $value): `f() = v` -- perl compiles it only where f
# is an :lvalue sub, whose value is the container it ends at. The value made,
# the sub called, and v stored there: a variable of the file (its global) or
# a package scalar, the same whoever reaches it. Another container -- one of
# the sub's own, an element, a choice -- is refused.
sub lvalue_sub_store ($b, $c, $v) {
    my $t = $c->target;
    my $ret = blessed($t) && $t->can('graph') && $t->graph ? $t->graph->returns->[0] : undef;
    my $lv = blessed($ret) && $ret->operation eq 'Return' && $ret->inputs->@* == 1 ? $ret->inputs->[0] : undef;
    my $file = blessed($lv) && $lv->operation eq 'LexicalAccess' && ( $lv->sigil // '' ) eq '$' && $lv->can('file') && $lv->file;
    out('an assignment to an lvalue sub whose value is not a scalar of the file or a package')
        unless $file || blessed($lv) && $lv->is_package_scalar && !( $b->is_topic($lv) && $b->topic_alias );
    my $val = $b->as($b->value($v), '%Slot');
    $b->value($c);
    # (a package scalar: the one its name holds where the store runs -- a
    # `local`'s or a glob bind's, not the first -- fifth final audit, Q9; one
    # a glob bind may give a literal dies there, which is refused)
    out('an assignment through an lvalue sub to a name a glob bind may give a literal')
        if !$file && $b->bound_scalar($lv) && $b->literal_bound($lv);
    my $ptr = $file ? $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named( $lv->global_key ) })
                    : $b->scalar_addr($lv);
    $b->emit(op => 'Store', type => 'void', inputs => [ $val, $ptr ]);
}

# A `local` OF A HASH'S ELEMENT BINDS THE SLOT, as one of a package scalar binds
# the name: the scalar there is saved, a new one put in its place, and each way
# out of the scope -- a die's too -- puts the old one back, or takes the element
# out where there was none. A reference to either scalar keeps it. What is saved
# (t2_hlocal: the hash, the key, the scalar) stays in a slot of the function's
# frame, empty while the element is not localized: a restore no `local` ran
# before (`local $h{k} = 1 if $c`) does nothing.

# local_elem([@reads], $hash, $key, $fresh): the element saved, and a new
# scalar put there unless a delete of it follows. @reads: saved_by_local's.
sub local_elem ($b, $was, $h, $key, $fresh) {
    my @was = $was->@* or out('a local of an element nothing restores');
    my $held = ( grep { defined } map { $b->{fn}{elem_locals}{ refaddr($_) } } @was )[0]
        // $b->emit_entry(op => 'Alloca', type => '%Slot*', attr => { name => 'an element localized' });
    $b->{fn}{elem_locals}{ refaddr($_) } = $held for @was;
    $b->emit(op => 'Store', type => 'void', inputs => [ $b->emit(op => 'HLocal', type => '%Slot', inputs => [ $h, $key ], attr => { fresh => $fresh }), $held ]);
}

# elem_restore($ElemRestore): what its `local` saved put back -- found from the
# read of the element B::SoN gives the restore, through the joins of a `local`
# under a condition.
sub elem_restore ($b, $s) {
    my ( %seen, %in, @held );
    my @todo = $s->inputs->[2];
    while ( my $n = shift @todo ) {
        next if !blessed($n) || $seen{ refaddr($n) }++;
        if ( $n->operation eq 'Phi' ) { push @todo, $n->inputs->@*; next }
        my $held = $b->{fn}{elem_locals}{ refaddr($n) } or next;
        push @held, $held unless $in{ refaddr($held) }++;
    }
    out('a restore of an element not saved before its local') unless @held;
    $b->emit(op => 'HLocalEnd', type => 'void', inputs => [$_]) for @held;
}

# saved_by_local($container, $index): this statement's reads of the element
# that a later ElemRestore puts back (through the joins of a local under a
# condition), or none -- each made now, before the store: what a value reads
# there too (`local $h{n} = $h{n} + 1`) is what the element held.
sub saved_by_local ($b, $c, $k) {
    # (the version the statement follows, or one before it with only reads
    # placed as versions between: `local $h{k} = $r->{pass}`)
    my %at;
    for ( my $m = $b->{fn}{stmt}->mem_in; blessed($m) && !$at{ refaddr($m) }; $m = $m->mem_in ) {
        $at{ refaddr($m) } = 1;
        last unless $m->operation =~ /\A(?:Subscript|Exists|PostfixDeref)\z/;
    }
    my $restored = sub ($n, $seen = {}) {
        return 0 if $seen->{ refaddr($n) }++;
        return !!grep { $_->operation eq 'ElemRestore' || $_->operation eq 'Phi' && __SUB__->( $_, $seen ) } grep { blessed($_) } ( $n->consumers // [] )->@*;
    };
    my @was = grep { $_->operation =~ /\A(?:Subscript|Exists)\z/ && ( $_->kind // '' ) eq 'hash' && blessed( $_->memory_operand ) && $at{ refaddr( $_->memory_operand ) }
                  && refaddr( $_->inputs->[0] ) == refaddr($c) && refaddr( $_->inputs->[1] ) == refaddr($k) && $restored->($_) }
        +($b->{fn}{own_nodes} // [])->@*;
    $b->value($_) for @was;
    return @was;
}

# store_field($FieldAccess, $val): a scalar field given $val, in its object.
sub store_field ($b, $target, $val) {
    my ($key, $sg) = $b->field_of($target);
    out("a store to a $sg field") unless $sg eq '$';
    my $self = $b->{fn}{self} // out('a field outside a method');
    $b->emit(op => 'HSet', type => 'void', inputs => [ $self, $b->const_str($key), $val ]);
    return;
}

# list_assign($Assign): `my ($x, undef, $y) = LIST`. Its inputs are its
# targets (`targets` of them) and then the list's items: the list is made, and
# each target is its element by place (undef past the end, as perl's). A
# target is the node later reads are, so its value is that element; one kept in
# memory is stored too. A `my` array or hash target takes the rest.
sub list_assign ($b, $s) {
    out('a local') if $s->can('local') && $s->local;
    my @in = $s->inputs->@*;
    my @t = splice @in, 0, $s->targets;
    # @_ ASSIGNED WHOLE (`@_ = ()`, `@_ = (1, 2)`): its elements are the new
    # values, no longer the caller's aliases (audit 3, N2: `@_ = ()` was not
    # applied). The sub's @_ array cleared and refilled where it stands.
    if (@t == 1 && blessed($t[0]) && $t[0]->operation eq 'ArgsSource') {
        my $list = $b->emit(op => 'NewArray', type => '%Array*');
        for my $e (grep { blessed($_) } @in) {
            if (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $b->array_of($e) ]) }
            else { $b->emit(op => 'APush', type => 'void', inputs => [ $list, $b->as($b->value($e), '%Slot') ]) }
        }
        my $args = $b->{fn}{argsarr} // out('@_ assigned whole in a sub not taking it as a list');
        $b->emit(op => 'AAssign', type => 'void', inputs => [ $args, $list ]);
        $b->{fn}{list_assigned}{ refaddr($s) } = [ $b->emit(op => 'ALen', type => 'i64', inputs => [$list]), $args ];
        return;
    }
    # AN ARRAY OR HASH FIELD ASSIGNED WHOLE (`@l = (9)`, `%h = $r->%*`): the
    # list made first (it may read the field), then the field's own
    # aggregate cleared and refilled -- a reference to it sees the new
    # contents. ITS VALUE, a sub's last (`method reset { @l = (9) }`), is by
    # the caller's context: the aggregate as it is now in a list, the count
    # of the list assigned in a scalar (perl's, `%h = ()` 0) -- see func.
    # Taken elsewhere, not T2's. ONE THROUGH A REFERENCE (`$r->@* = LIST`) the
    # same, its aggregate made where the reference is undef.
    my $whole = @t == 1 && blessed($t[0]) ? $t[0]->operation eq 'FieldAccess' ? ( $b->field_of($t[0]) )[1] : $t[0]->operation eq 'PostfixDeref' ? $t[0]->sigil // '' : '' : '';
    if ($whole =~ /\A[\@%]\z/) {
        my $h = $whole eq '%';
        # (a read after it takes it as its memory; the next statement as its control)
        my @used = grep {
            my $u = $_;
            $u->operation !~ /\A(?:Loop|If|Region|Proj)\z/ && !( $u->operation eq 'Phi' && $u->memory )
                && grep { blessed($_) && refaddr($_) == refaddr($s) } $u->inputs->@*
        } grep { blessed($_) } ( $s->consumers // [] )->@*;
        out('the value of a list assignment to an array or hash') if grep {
            !( $_->operation eq 'Return' && $_->inputs->@* == 1 && blessed( $b->{fn}{ret} ) && refaddr($_) == refaddr( $b->{fn}{ret} ) && $b->{fn}{in_func} )
            # (`%a = %b = ()`: all the next assigns, right after this one)
            && !( $_->operation eq 'Assign' && defined $_->targets && $_->targets == 1 && $_->inputs->@* == 2 && !_at_first( $_, $s ) )
        } @used;
        my @v = grep { blessed($_) } @in;
        my $list = $b->emit(op => 'NewArray', type => '%Array*');
        for my $e (@v) {
            if ( my $la = $b->{fn}{list_assigned}{ refaddr($e) } ) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $la->[1] ]) }
            elsif (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $b->array_of($e) ]) }
            else { $b->emit(op => 'APush', type => 'void', inputs => [ $list, $b->as($b->value($e), '%Slot') ]) }
        }
        # (a deref that is the target is this store's place, not a read before it)
        my $read = sub ($r) { refaddr($r) != refaddr( $t[0] ) };
        local $b->{fn}{writing} = 1 if $t[0]->operation eq 'PostfixDeref';
        my $agg = $h ? $b->hash_of($t[0]) : $b->array_of($t[0]);
        $b->emit(op => $h ? 'HAssign' : 'AAssign', type => 'void', inputs => [ $agg, $list ]);
        # (its value, returned: the count assigned, and the aggregate's list)
        $b->{fn}{list_assigned}{ refaddr($s) } = [ $b->emit(op => 'ALen', type => 'i64', inputs => [$list]),
            $h ? $b->emit(op => 'HPairs', type => '%Array*', inputs => [$agg]) : $agg ] if @used;
        return;
    }
    # AN ARRAY OR HASH TARGET (`my ($f, @rest) = f()`) takes the rest: a `my`
    # one (the assign is on both chains here, wire v2's L5: its reads are at
    # its version or after). Another (a package's, a closure's) is not T2's.
    # AN ELEMENT, A SLICE, A CAPTURED SCALAR (B::SoN names each by the node
    # that is its place, the Assign on the chain): stored there, see below.
    my $pinned = $s->is_pinned;
    my $is_cell = sub ($t) { $t->operation eq 'MakeCell' && !( blessed( $t->inputs->[0] ) && $t->inputs->[0]->operation eq 'LexicalAccess' && ( $t->inputs->[0]->sigil // '' ) =~ /\A[\@%]\z/ ) };
    # (a `my` array or hash made where it stands, in a loop's body: a new one each pass)
    my $made_here = sub ($t) { $t->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && defined $t->symbol && _is_list($t) };
    out('a list assignment to an array or hash') if grep {
        !( blessed($_) && ( $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$'
                            || $_->operation eq 'Constant' && ( $_->const_type // '' ) eq 'undef'
                            || $_->is_my_array || $_->is_my_hash || $_->operation eq 'FieldAccess' || $made_here->($_)
                            || $pinned && ( $_->operation =~ /\A(?:Subscript|Slice)\z/ || $is_cell->($_) ) ) )
    } @t;
    my $list = $b->emit(op => 'NewArray', type => '%Array*');
    for my $e (grep { blessed($_) } @in) {
        if (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $b->array_of($e) ]) }
        else { $b->emit(op => 'APush', type => 'void', inputs => [ $list, $b->as($b->value($e), '%Slot') ]) }
    }
    # (its value in scalar context: the count of the list assigned)
    $b->{fn}{memo}{ refaddr($s) } = $b->emit(op => 'ALen', type => 'i64', inputs => [$list])
        if $b->_value_read($s) || grep { !( $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' ) && $_->operation ne 'Constant' } @t;
    # EVERY PLACE BEFORE ANY STORE, as perl: the list is made, then each
    # target's place (its index or key, its container), then the stores, left
    # to right -- `($a[0], $a[$a[0]]) = ...` reads the second index before the
    # first store. %place: a target => the stores it takes, one per value (a
    # slice one per index, in their order).
    my %place;
    for my $t (@t) {
        if ( $t->operation eq 'Subscript' ) {
            $place{ refaddr($t) } = [ $b->element_place( $t->inputs->@[0, 1], ( $t->can('kind') ? $t->kind // 'array' : 'array' ), $s, $t ) ];
        }
        elsif ( $t->operation eq 'Slice' ) {
            # A SLICE'S INPUTS are its indices (or keys) and then what it is of.
            my @ix = grep { blessed($_) } $t->inputs->@*;
            my $of = pop @ix;
            my $kind = $t->kind // '';
            out("a list assignment to a slice of kind $kind") unless $kind =~ /\A(?:array|hash)\z/;
            # shortcut: how many values a slice takes is how many indices it
            # has, known here only where each is one scalar written out.
            out('a list assignment to a slice whose indices are a list made at run time') if grep { _is_list($_) } @ix;
            out('a list assignment to a slice of @_') if blessed($of) && $of->operation eq 'ArgsSource';
            # B::SoN COUNTS A SLICE AS ONE PLACE: in `(@a[0, 1], $z) = (1, 2, 3)`
            # it binds $z to the 2, and every later read of $z is that constant.
            # Nothing here can put the 3 back: refused.
            out('a list assignment to a slice and then another target (B::SoN binds what follows a slice one place per slice)')
                if @ix != 1 && refaddr($t) != refaddr( $t[-1] );
            $place{ refaddr($t) } = [ map { $b->element_place( $of, $_, $kind, $s, $t ) } @ix ];
        }
        elsif ( $t->operation eq 'FieldAccess' && ( $b->field_of($t) )[1] eq '$' ) {   # (into its object)
            $place{ refaddr($t) } = [ sub ($val) { $b->store_field( $t, $val ) } ];
        }
        elsif ( $is_cell->($t) ) {
            # A CAPTURED SCALAR: its cell is the variable's own storage (CellWrite).
            my $ptr = $b->value($t);
            $place{ refaddr($t) } = [ sub ($val) {
                $b->emit(op => 'Store', type => 'void', inputs => [ $val, $ptr ]);
                return;
            } ];
        }
    }
    my %val;
    my $at = 0;
    my $all = $list;
    for my $t (@t) {
        my $i = $at++;
        if ( my $stores = $place{ refaddr($t) } ) {
            # (each store its value by place, undef past the list's end)
            my $n = 0;
            $_->( $b->emit(op => 'AGet', type => '%Slot', inputs => [ $list, $b->emit(op => 'Const', type => 'i64', attr => { value => $i + $n++ }) ]) ) for $stores->@*;
            $at = $i + $stores->@*;
            next;
        }
        next unless $t->operation =~ /\A(?:LexicalAccess|FieldAccess)\z/ || $made_here->($t);
        my $sigil = $t->operation eq 'FieldAccess' ? ( $b->field_of($t) )[1] : $made_here->($t) ? _whole($t) : $t->sigil // '';
        if ($sigil ne '$') {
            # THE REST, into the variable's own array or hash (in place: a
            # read made before it is made first); nothing is left for a
            # target after it (undef, or empty).
            my $h = $sigil eq '%';
            # (A `my` IN A LOOP BODY is a new one each pass, which the wire
            # does not say this is: a reference kept past the pass would see
            # the next pass's -- "3 6 6" for "3 2 6")
            out('a list assignment to an array or hash a reference is taken of, in a loop')
                if $b->{fn}{fresh_pass} && !$made_here->($t) && !$b->fresh_var($t) && ( $t->can('shared') && $t->shared || grep { blessed($_) && $_->operation eq 'Ref' } ( $t->consumers // [] )->@* );
            my $rest = $b->emit(op => 'ArgsFrom', type => '%Array*', inputs => [ $list, $b->emit(op => 'Const', type => 'i64', attr => { value => $i }) ]);
            # AN ODD LIST INTO A HASH: the last key's value undef, as perl's --
            # which warns of it where warnings may be on, and chalk raises none:
            # stopped there at run time, not answered without the warning.
            if ( $h && $b->warnings_may_be_on ) {
                my $odd = $b->emit(op => 'Arith', type => 'i64', attr => { op => 'and' },
                    inputs => [ $b->emit(op => 'ALen', type => 'i64', inputs => [$rest]), $b->emit(op => 'Const', type => 'i64', attr => { value => 1 }) ]);
                $b->emit(op => 'StopUnless', type => 'void', inputs => [
                    $b->emit(op => 'Cmp', type => 'i1', inputs => [ $odd, $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }) ], attr => { op => 'eq' }),
                    $b->const_str("an odd number of elements in a hash assignment (perl warns): stopped (chalk, T2)\n") ]);
            }
            $b->emit(op => $h ? 'HAssign' : 'AAssign', type => 'void', inputs => [ $h ? $b->hash_of($t) : $b->array_of($t), $rest ]);
            ( $list, $at ) = ( $b->emit(op => 'NewArray', type => '%Array*'), 0 );
            next;
        }
        my $v = $b->emit(op => 'AGet', type => '%Slot', inputs => [ $list, $b->emit(op => 'Const', type => 'i64', attr => { value => $i }) ]);
        $val{ $t->symbol } = $v;
        $b->{fn}{lvals}{ $t->symbol } = $v;
        # (A TARGET KEPT IN MEMORY is a read at the version before too, made
        # before this store (Control's walk): it keeps that value -- `($x,$y)
        # = ($y,$x)` with \$x taken gave `2 2` for `2 1` (audit 2026-11-22,
        # risk 4). A read after names this Assign.)
        # ONE AN EARLIER LIST ASSIGN GAVE ITS VALUE is that value for good, as in
        # `my ($u, $v) = @l; my $k = $u; ($u, $v) = @m`: $k is the first $u.
        # (`my ($u, $v) = @_` is no statement, and gives it when it is read: now)
        $b->value($t) if $b->{fn}{argsarr} && !$b->{fn}{memo}{ refaddr($t) } && !$s->is_args_list_assign
            && grep { blessed($_) && $_->is_args_list_assign && grep { blessed($_) && refaddr($_) == refaddr($t) } $_->inputs->@[ 0 .. $_->targets - 1 ] } ( $t->consumers // [] )->@*;
        $b->{fn}{memo}{ refaddr($t) } //= $v;
        my $kept = $t->is_location ? $t : $b->_read_in_memory($t);
        $b->emit(op => 'Store', type => 'void', inputs => [ $v, $b->location($kept) ]) if $kept;
    }
    # ITS VALUE, handed back by a sub (its last statement, or a merge's way):
    # the count of the list assigned, and its targets as they are now.
    if ( !( grep { !( $_->operation eq 'Constant' || $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' ) } @t )
        && grep { blessed($_) && ( $_->operation eq 'Return' || $_->operation eq 'Phi' && !$_->memory ) && grep { blessed($_) && refaddr($_) == refaddr($s) } $_->inputs->@* } ( $s->consumers // [] )->@* ) {
        my $now = $b->emit(op => 'NewArray', type => '%Array*');
        for my $i ( 0 .. $#t ) {
            $b->emit(op => 'APush', type => 'void', inputs => [ $now, $t[$i]->operation eq 'Constant'
                ? $b->emit(op => 'AGet', type => '%Slot', inputs => [ $all, $b->emit(op => 'Const', type => 'i64', attr => { value => $i }) ]) : $val{ $t[$i]->symbol } ]);
        }
        $b->{fn}{list_assigned}{ refaddr($s) } = [ $b->emit(op => 'ALen', type => 'i64', inputs => [$all]), $now ];
    }
    # A READ MADE AFTER IT (its input this Assign): the target's element; a
    # variable it does not assign, what the last list assign before it gave
    # (`my ($t) = @_; my ($f) = caller; ... $t`: $t's version is this Assign).
    for my $r (grep { blessed($_) && $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' } ( $s->consumers // [] )->@*) {
        next if $b->{fn}{memo}{ refaddr($r) } || $b->{fn}{args}{ refaddr($r) };
        next if $r->is_assign_target;
        # (B::SoN reads it AT this Assign's version: its mem_in)
        next unless grep { blessed($_) && refaddr($_) == refaddr($s) } $r->inputs->@*, $r->mem_in;
        if ( exists $val{ $r->symbol } ) { $b->{fn}{memo}{ refaddr($r) } = $val{ $r->symbol }; next }
        # (ONE KEPT IN MEMORY: this one left it as it was, so it is read from
        # its place, as any read of it is -- the last list assign walked may be
        # in an arm not taken, or a store by reference have changed it since)
        next if $r->is_location && !$r->place;
        my $last = $b->{fn}{lvals}{ $r->symbol } // out('a read after a list assignment of no target (' . $r->symbol . ')');
        # (an argument is read where it is: as `my (...) = @_` reads keep it)
        if ( $b->{fn}{args_vals}{ refaddr($last) } ) { $b->{fn}{args}{ refaddr($r) } = $last } else { $b->{fn}{memo}{ refaddr($r) } = $last }
    }
}

# list_assigned($Assign) -> [its count, the list of its targets after it]: a
# list assign's value, which its sub hands back in its caller's context.
sub list_assigned ($b, $s) {
    $b->bind_list($s) if $s->binds_a_list;
    return $b->{fn}{list_assigned}{ refaddr($s) } // out('the value of a list assignment');
}

# _read_in_memory($target) -> a read of the target's variable at a version, or
# undef: the variable is kept in memory, though this target, a write, names no
# version (`my ($w, $s) = ...; ($w, $s) = ($2, $x); $s->m` hands m $s's place).
sub _read_in_memory ($b, $target) {
    my ($read) = grep { $_->operation eq 'LexicalAccess' && $_->is_location && $_->name eq $target->name } +( $b->{fn}{own_nodes} // [] )->@*;
    return $read;
}

# scope_drop($ScopeDrop): the end of a scope's hold on its operand -- read here,
# so that it is given up after, where this is the last of it (Ownership). A
# variable on the stack is undef again. With no operand, a statement's end:
# what the subs it called handed on goes (none of what was there before this one).
sub scope_drop ($b, $s) {
    my ($v) = grep { blessed($_) } $s->inputs->@*;
    if ( !$v ) {
        my $from = $b->{fn}{handed_from} //= $b->emit_entry(op => 'HandedMark', type => 'i64');
        $b->emit(op => 'HandedEnd', type => 'void', inputs => [$from]);
        return;
    }
    # (a file handle's: closed here, but for another variable holding it -- which
    # a use of this one from here on is, `$k = $o`: the handle as it is now)
    if ( !$b->fresh_var($v) && $b->opened_fh($v) ) {
        $b->{fn}{memo}{ 'fh-left:' . refaddr($v) } = $b->fh_handle($v);
        $b->emit(op => 'CellEnd', type => 'void', inputs => [ $b->fh_cell($v) ]);
        return;
    }
    # (one made anew each pass: this pass's cell, a closure's to keep)
    if ( $b->fresh_var($v) ) {
        my $held = $b->{fn}{locs}{ 'fresh:' . $v->name . '#' . ( $v->can('targ') ? $v->targ // '' : '' ) };
        $b->emit(op => 'CellEnd', type => 'void', inputs => [$held]) if $held;
        return;
    }
    if ( $v->operation eq 'LexicalAccess' && $v->is_location && ( $v->sigil // '$' ) eq '$' ) {
        my $at = $b->location($v);
        $b->emit(op => $at->op eq 'Alloca' ? 'CellEnd' : 'ScopeEnd', type => 'void', inputs => [$at]);
        return;
    }
    my $n = $v->is_my_hash ? $b->hash_of($v) : $b->value($v);

    if ( $s->handed_on ) { $b->emit(op => 'HandOn', type => 'void', inputs => [ $b->as( $n, '%Slot' ) ]) }
    else { $b->emit(op => 'ScopeEnd', type => 'void', inputs => [$n]) }
    return;
}

# bind_list($Assign): a list assign that is a record (binds_a_list) bound, once
# on any way: the list's elements copied out as they stand here. Done where the
# last statement it reads has run (walk),
# or at a target's first read (value).
sub bind_list ($b, $s) {
    return if $b->{fn}{memo}{ 'record:' . refaddr($s) }++;
    $b->list_assign($s);
}

# _cell_variable($cell) -> the location a MakeCell holds: the variable of its
# name in this function (B::SoN spells each variable's name once, a second
# `my $x` as `$x__2`), or undef.
sub _cell_variable ($b, $cell) {
    my $want = $cell->can('cell_name') ? ( $cell->cell_name // '' ) : '';
    my ($at) = grep { $_->operation eq 'LexicalAccess' && $_->is_location && $_->name eq $want } +( $b->{fn}{own_nodes} // [] )->@*;
    return $at;
}

1;
