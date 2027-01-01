# ABOUTME: The LLVM builder's calls: subs as functions,  and its assignments, method calls
# ABOUTME: through the run-time MOP, constructors, code values (methods of Chalk::Target::LLVM::Builder).
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Builder;


our $FRAMES;   # the program reads caller: every call of a sub says where it is
our $SCALAR_COPY = 0;   # (in the copy of a sub its scalar-context calls run, a call it hands on is one of want=scalar)

# ownership() -> T1's analysis of who owns what (Chalk::IR::Analysis::Ownership), of this program.
sub ownership ($b) {
    return $b->{ownership} //= do {
        my %graphs;
        for my $c ( $b->{mop} ? $b->{mop}->classes : () ) {
            $graphs{ $c->name . '::' . $_->name } = $_->graph for $c->subs, $c->methods;
            # (a class's constructor runs its field initialisers and its ADJUST blocks)
            $graphs{ $c->name . '::new' } = undef if _is_feature_class($c);
        }
        # (and a sub a glob gives a package as the program runs)
        $graphs{"$_\@glob"} = undef for keys $b->glob_code_writes->%*;
        Chalk::IR::Analysis::Ownership->run(\%graphs);
    };
}

# ties() -> true where the program ties a variable
sub ties ($b) {
    return $b->{ties} //= grep( { $_->operation eq 'Call' && $_->is_tie_builtin } _all_nodes( $b->{mop}, $b->{root_ret} ) ) ? 1 : 0;
}

# may_borrow() -> true where no op but a call runs the program's code (a tie's
# class, an overloaded operator's, a signal handler), and none of it can see
# when a value goes (a DESTROY).
sub may_borrow ($b) {
    return 0 if $b->destroys || $b->special_containers->{'%SIG'};
    return 0 if $b->ties;
    return !grep { my %o = $_->overloads; %o } $b->{mop} ? $b->{mop}->classes : ();
}

sub emit_call ($b, %a) {
    # THE CALL'S SITE, for caller in the callee: pushed before, popped after
    # (before a dying call unwinds, so the stack stays the calls still open).
    my $site = delete $a{site};
    if ($FRAMES && $site) {
        out('a call caller would read with no site from B::SoN') unless $site->can('line') && defined $site->line;
        $b->emit(op => 'FramePush', type => 'void', inputs => [
            $b->const_str( $site->site_package // 'main' ), $b->const_str( $site->file // '' ),
            $b->emit(op => 'Const', type => 'i64', attr => { value => $site->line }) ]);
    }
    my $quiet = $site && $b->ownership->quiet($site);
    my $r = $b->emit( %a, attr => { ( $a{attr} // {} )->%*, quiet => $quiet } );
    $b->emit(op => 'FramePop', type => 'void') if $FRAMES && $site;
    $b->after_call;
    return $r;
}

# after_call(): a call that may come back dying (a die in it, an eval open up
# the calls): to the open eval's catch, else on up (this function returns).
sub after_call ($b) {
    return unless $b->{has_eval};
    my $f = ( $b->{fn}{evals} // [] )->[-1];
    return unless $f || $b->{fn}{in_func};
    my $d = $b->emit(op => 'IsDying', type => 'i1');
    my $here = $b->{fn}{cur};
    my $go = $f ? $b->eval_catch($f) : $b->rethrow_way // do {
        my $up = $b->new_block('unwind');
        $up->{term} = [ 'retval', $b->emit(op => 'Undef', type => '%Slot') ];
        $up;
    };
    # (leaving a loop aliasing $_: what it held put back on the way)
    if ( $b->topic_saves_left($f) ) {
        my $back = $b->new_block('topic_back');
        $b->topic_put_back($f);
        $back->{term} = [ 'br', $go ];
        $go = $back;
    }
    my $cont = $b->new_block('cont');
    $here->{term} = [ 'condbr', $d, $go, $cont ];
    $b->{fn}{cur} = $cont;
}

# rethrow_way() -> with no eval open in this function, the block the statement
# being lowered goes to when it comes back dying, where B::SoN gave it a way
# out (design B1: an Exc, the restores of the `local`s live there, an Unwind
# marked rethrow): walked now, in a block of its own, from the values made so
# far; undef where it has none (nothing live: the default unwind is right).
sub rethrow_way ($b) {
    my $s = $b->{fn}{stmt};
    my ($x) = blessed($s) ? grep { blessed($_) && $_->operation eq 'Exc' && refaddr( $_->inputs->[0] ) == refaddr($s) } ( $s->consumers // [] )->@* : ();
    return undef unless $x;
    $b->{fn}{rethrows_taken}{ refaddr($x) } = 1;
    my $here = $b->{fn}{cur};
    my $blk  = $b->new_block('rethrow');
    {
        local $b->{fn}{memo}        = { $b->{fn}{memo}->%* };
        local $b->{fn}{stmt};
        my $at = $b->walk($x);
        out('a rethrow edge that ends in no rethrow') unless blessed($at) && $at->operation eq 'Unwind' && $at->rethrow;
    }
    $b->{fn}{cur} = $here;
    return $blk;
}

# isa_write($EntryWrite) -> true when it is `our @ISA = (LIST)` (any
# package's), its parents now the list's values, in order.
sub isa_write ($b, $s) {
    my ($to, $from) = $s->inputs->@*;
    return 0 unless $to isa Chalk::IR::Node && $to->is_isa_array;
    my $pkg = $to->package;
    out('an @ISA of no known package') unless defined $pkg && length $pkg;
    out('an @ISA written from what is not a list of names') unless blessed($from) && $from->operation eq 'ArrayLiteral';
    out('an @ISA of a list') if grep { _is_list($_) } $from->inputs->@*; # static type
    my $arr = $b->emit(op => 'NewArray', type => '%Array*');
    $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $b->as($b->value($_), '%Slot') ]) for $from->inputs->@*;
    $b->emit(op => 'MopIsaSet', type => 'void', inputs => [ $b->const_str($pkg), $arr ]);
    return 1;
}

# args_elem($Assign, $read) -> @_'s element a `my (...) = @_` target is.
sub args_elem ($b, $s, $r) {
    my @t = $s->inputs->@[ 0 .. $s->inputs->$#* - 1 ];
    # (the last may be slurpy: the arguments from its position on)
    out('a `my (...) = @_` of what is not a scalar') if grep { !blessed($_) || $_->operation ne 'LexicalAccess' || ( $_->sigil // '' ) ne '$' } @t[ 0 .. $#t - 1 ];
    out('a `my (...) = @_` of what is not a variable') unless blessed($t[-1]) && $t[-1]->operation eq 'LexicalAccess';
    my ($i) = grep { $t[$_]->symbol eq $r->symbol && ( $t[$_]->sigil // '' ) eq ( $r->sigil // '' ) } 0 .. $#t;
    out('a read after `my (...) = @_` of no target') unless defined $i;
    my $sg = $t[$i]->sigil // '$';
    return $b->args_rest($b->{fn}{argsarr}, $i, $sg) if $sg ne '$';
    my $ix = $b->emit(op => 'Const', type => 'i64', attr => { value => $i });
    return $b->emit(op => 'AGet', type => '%Slot', inputs => [ $b->{fn}{argsarr}, $ix ]);
}

# _only_counts_args(@nodes) -> true when all a body asks of @_ is its count.
sub _only_counts_args (@n) {
    return !grep { $_->operation eq 'ArgsSource' && grep { blessed($_) && $_->operation ne 'Count' } ( $_->consumers // [] )->@* } @n;
}

# args_rest($argsarr, $k, $sigil) -> the arguments from position k on: a fresh
# array, or (sigil %) a fresh hash of those pairs -- a slurpy target's copy.
sub args_rest ($b, $arr, $k, $sg) {
    my $rest = $b->emit(op => 'ArgsFrom', type => '%Array*', inputs => [ $arr, $b->emit(op => 'Const', type => 'i64', attr => { value => $k }) ]);
    return $rest if $sg eq '@';
    out("a slurpy $sg") unless $sg eq '%';
    my $h = $b->emit(op => 'HNew', type => '%Slot');
    $b->emit(op => 'HFromArray', type => 'void', inputs => [ $h, $rest ]);
    return $h;
}

# param_value($argsarr, $Parameter, $at) -> a signature's parameter, its
# argument at $at of @_: a slurpy one a copy of the rest; an optional one its
# argument if passed, else its default -- by `//=` its argument if defined, by
# `||=` if true: an absent one reads undef. (Audit 6, U1: uh01 ug01 ug02 uf26.)
sub param_value ($b, $arr, $p, $at) {
    my $sg = $p->can('sigil') ? $p->sigil // '$' : '$';
    return $b->args_rest($arr, $at, $sg) if $sg ne '$';
    my $ix = $b->emit(op => 'Const', type => 'i64', attr => { value => $at });
    my $v = $b->emit(op => 'AGet', type => '%Slot', inputs => [ $arr, $ix ]);
    return $v unless blessed( $p->inputs->[0] );
    my $when = $p->can('default_when') ? $p->default_when // 'absent' : 'absent';
    my $keep = $when eq 'undef' ? $b->emit(op => 'Defined', type => 'i1', inputs => [$v])
             : $when eq 'false' ? $b->truth($v)
             : $b->emit(op => 'Cmp', type => 'i1', inputs => [ $b->emit(op => 'ALen', type => 'i64', inputs => [$arr]), $ix ], attr => { op => 'gt' });
    return $b->emit(op => 'Select', type => '%Slot', inputs => [ $keep, $v, $b->as( $b->value( $p->inputs->[0] ), '%Slot' ) ]);
}

# list_args_assign($Assign): `my (...) = @_` on the chain in the list
# convention: each target, and each read of one after it, is @_'s element
# now -- made here, before a shift after it. (A read there of a variable it
# does not assign is that variable's own.)
sub list_args_assign ($b, $s) {
    my @t = $s->inputs->@[ 0 .. $s->inputs->$#* - 1 ];
    my %target = map { ( ( $_->sigil // '' ) . $_->symbol => 1 ) } grep { blessed($_) && $_->operation eq 'LexicalAccess' } @t;
    for my $r ( @t, grep { blessed($_) && $_->operation eq 'LexicalAccess' && $target{ ( $_->sigil // '' ) . $_->symbol } } ( $s->consumers // [] )->@* ) {
        $b->{fn}{memo}{ refaddr($r) } //= $b->args_elem($s, $r);
    }
    for my $t (grep { blessed($_) && $_->operation eq 'LexicalAccess' && $_->is_location } $s->inputs->@[ 0 .. $s->inputs->$#* - 1 ]) {
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->{fn}{memo}{ refaddr($t) }, $b->location($t) ]);   # (see args_assign)
    }
}

# args_assign($Assign): `my ($x, $y) = @_` on the chain. Each target is an
# argument; a read of one made after it (its input this Assign) is too. A
# target or read not an argument is not T2's (it would read undef).
sub args_assign ($b, $s) {
    my @t = $s->inputs->@[ 0 .. $s->inputs->$#* - 1 ];
    out('a `my (...) = @_` of what is not a scalar') if grep { !blessed($_) || $_->operation ne 'LexicalAccess' || ( $_->sigil // '' ) ne '$' } @t;
    my %arg_of;
    for my $t (@t) {
        my $a = $b->{fn}{args}{ refaddr($t) } // out('a `my (...) = @_` target that is not an argument');
        $arg_of{ $t->symbol } = $a;
        $b->{fn}{lvals}{ $t->symbol } = $a;
        $b->{fn}{args_vals}{ refaddr($a) } = 1;
        # A TARGET KEPT IN MEMORY (a closure captures it): the argument stored
        # there too -- read through its cell, it was undef ("0 0" for "10 50").
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->as($a, '%Slot'), $b->location($t) ]) if $t->is_location;
    }
    for my $r (grep { blessed($_) && $_->operation eq 'LexicalAccess' } ( $s->consumers // [] )->@*) {
        next if $b->{fn}{args}{ refaddr($r) };
        next if $r->is_assign_target;   # the next list assign's target, versioned by this one
        out('a read after `my (...) = @_` of no target') unless blessed( $r->mem_in ) && refaddr( $r->mem_in ) == refaddr($s);
        $b->{fn}{args}{ refaddr($r) } = $arg_of{ $r->symbol } // out('a read after `my (...) = @_` of no target');
    }
}

# plain_anon($Call) -> true for a direct call of an anonymous sub that
# CAPTURES NOTHING, its code value folded away (B::SoN keeps no AnonSub for
# `my $f = sub { $_[0] * 3 }; $f->(14)`): a sub as a named one is, called
# directly. (A variable it captures: a CellParam, or an outer `my` aggregate
# it reads -- shared, or of no version of its own.)
sub plain_anon ($b, $c) {
    return 0 unless ( $c->name // '' ) =~ /__(?:ANON|EVAL)__/;
    my $t = $c->can('target') ? $c->target : undef;
    return 0 unless blessed($t) && $t->can('graph') && $t->graph;
    # (A FILE LEXICAL it reads -- `my @a; my sub t { scalar @a }` -- is no
    # capture: one variable for the program, reached as a named sub reaches it)
    return 0 if grep { $_->operation eq 'CellParam'
        || $_->operation eq 'LexicalAccess' && !( $_->can('file') && $_->file )
           # (an outer aggregate of no version of its own: a scalar it captures is
           # a CellParam -- `my ( $op, $f ) = (...)`'s are its own, WireReads.pm)
           && ( $_->shared || ( $_->sigil // '' ) =~ /\A[\@%]\z/ && !defined $_->inputs->[0] && !blessed( $_->mem_in ) ) } $t->graph->component;
    return 0 if grep { $_->operation eq 'AnonSub' && ( $_->name // '' ) eq $c->name } +($b->{fn}{own_nodes} // [])->@*;
    out('a closure called directly and as a code value') if ( $b->{funcs}{ refaddr($t) } // {} )->{closure};
    return 1;
}

# call($Call) -> the %Slot a direct call of a sub returns: its function, made
# once, called with each argument boxed (one not passed is undef).
sub call ($b, $c) {
    # A DIRECT CALL OF A CLOSURE (`$f->()` B::SoN resolved): through the code
    # value its AnonSub makes in this function -- its cells are there.
    my $plain = $b->plain_anon($c);
    if (( $c->name // '' ) =~ /__(?:ANON|EVAL)__/ && !$plain) {
        my @anon = grep { $_->operation eq 'AnonSub' && ( $_->name // '' ) eq $c->name } +($b->{fn}{own_nodes} // [])->@*;
        # (ITS CODE VALUE FOLDED AWAY -- `my $c = sub {...}; $c->(1)` -- the
        # AnonSub hangs off the cells it captures, after its statement)
        @anon = grep { $_->operation eq 'AnonSub' && ( $_->name // '' ) eq $c->name } Chalk::IR::Graph::own_nodes( $b->{fn}{ret} )
            unless @anon;
        out('a direct call of a closure made elsewhere') unless @anon == 1;
        my @args = $c->inputs->@*;
        my $code = $b->value( $anon[0] );
        # A SIGNATURE'S ARITY where the call's count is known: perl dies on
        # another -- refused by name here (its entry's check is a run-time stop).
        my $fn = $b->{funcs}{ refaddr( $c->target // 0 ) };
        if ($fn && defined $fn->{sig_min} && !grep { _is_list($_) } @args) {
            out('a call of a closure\'s signature with another arity (perl dies)')
                if @args < $fn->{sig_min} || defined $fn->{sig_max} && @args > $fn->{sig_max};
        }
        return $b->code_call($c, $code, @args);
    }
    # A CALL OF A C FUNCTION (Chalk::Native, chalk's FFI: its own Perl's only).
    if ( my $sig = Chalk::Native::signature( $c->name ) ) {
        my @args = grep { blessed($_) } $c->inputs->@*;
        out( 'a call of ' . $c->name . ' with ' . @args . ' arguments (its C signature takes ' . $sig->{args}->@* . ')' ) unless @args == $sig->{args}->@*;
        return $b->emit_call(op => 'NativeCall', type => '%Slot', attr => { %$sig }, inputs => [ map { $b->as( $b->value( $args[$_] ), $sig->{args}[$_] =~ /\A(?:%Slot|i8\*)\z/ ? '%Slot' : 'i64' ) } 0 .. $#args ]);
    }
    # utf8::decode: its argument (an alias, @_'s), well-formed UTF-8, tagged
    # utf8 in place -- a coercion, its bytes unchanged (t2_utf8_decode); one
    # tagged utf8 already, a null op (owner, 2026-12-22: the tag is trusted).
    # utf8::encode: its argument its UTF-8 octets, a string of bytes, in place;
    # it gives nothing (so in a list no undef).
    if ( $c->can('decodes_utf8') && ( $c->decodes_utf8 || $c->encodes_utf8 ) ) {
        my @args = grep { blessed($_) } $c->inputs->@*;
        out( 'a ' . $c->name . ' of other than one scalar' ) unless @args == 1 && !_is_list( $args[0] );
        out('a utf8::encode whose value a list takes') if $c->encodes_utf8 && _list_use($c);
        my $arr = do { local $b->{fn}{arg_call} = $c; local $b->{fn}{alias_writes} = 1; $b->args_array(@args) };
        my $msg = ' at ' . ( $c->can('file') ? $c->file // '-' : '-' ) . ' line ' . ( $c->can('line') ? $c->line // 0 : 0 ) . ".\n";
        $b->{strs}{$msg} //= scalar keys $b->{strs}->%*;
        return $b->emit(op => $c->encodes_utf8 ? 'Utf8Encode' : 'Utf8Decode', type => '%Slot', inputs => [$arr], attr => { msg => $msg, id => $b->{strs}{$msg} });
    }
    my $sub = $c->target;
    out( $c->name . ' is XS: there is no Perl source to compile' ) if $c->can('xs') && $c->xs;
    # A SUB A GLOB IS GIVEN AT RUN TIME (and no other, here): found in its
    # package's run-time stash where it is called (glob_call).
    return $b->glob_call($c) if $b->is_glob_call($c);
    out('a direct call with no sub') unless blessed($sub) && $sub->can('graph') && $sub->graph;
    my $fn = $b->func($sub, $c->name);
    $fn->{called_open} = 1 if $fn->{open};
    # A SUB NO PACKAGE DEFINES, ITS PACKAGE'S AUTOLOAD RUN in its place
    # (Analysis's target, the name it autoloads): perl sets that package's $AUTOLOAD to the full name
    # called, first.
    if ( defined( my $full = $c->can('autoloads') ? $c->autoloads : undef ) ) {
        my $pkg = blessed( $sub->class ) ? $sub->class->name : $sub->class // 'main';
        $b->mop_store( $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named("${pkg}::AUTOLOAD") }), $b->as( $b->const_str($full), '%Slot' ) );
    }
    my @args = $c->inputs->@*;

    # A CLOSURE OF A METHOD READING ITS FIELDS is handed the object, last:
    # called from that method only (its name is the closure's prefix).
    my @self;
    if ($fn->{self_arg}) {
        my $in = $b->{fn}{func_name} // '';
        out('a closure reading its method\'s fields, called other than from that method')
            unless $b->{fn}{self} && length $in && ( $c->name // '' ) =~ /\A\Q$in\E::__ANON__/;
        @self = ( $b->{fn}{self} );
    }
    # `&f;` IS CALLED WITH THE CALLER'S OWN @_ (the same array: a shift there
    # is seen here): both must take @_ as an array.
    if ($c->can('shares_args') && $c->shares_args) {
        # (ONE THAT READS NO @_ sees none of it: called with nothing. At the
        # program's top @_ is empty: a new one.)
        if (!$fn->{list} && !$fn->{nargs} && !$fn->{signature}) {
            $b->set_want($c) if $fn->{listret} || $fn->{reads_want};
            return $b->emit_call(op => 'Call', type => '%Slot', inputs => [@self], attr => { fn => $fn->{name} }, site => $c);
        }
        local $b->{fn}{argsarr} = $b->{fn}{argsarr} // ( $b->{fn}{in_func} ? undef : $b->emit(op => 'NewArgs', type => '%Array*') );
        out('an & call sharing @_ of a sub not taking it as a list') unless $fn->{list} && $b->{fn}{argsarr};
        $b->set_want($c) if $fn->{listret} || $fn->{reads_want};
        return $b->emit_call(op => 'Call', type => '%Slot', inputs => [ $b->{fn}{argsarr}, @self ], attr => { fn => $fn->{name} }, site => $c);
    }
    # A SIGNATURE WITH A SLURPY TAIL dies with too few arguments, or an odd
    # count into a slurpy hash (perl's "Too few arguments", "Odd name/value"):
    # refused by name where the call's count is known, as it was before.
    if (defined $fn->{maxargs}) {
        out('a call of a signature with too many arguments (perl dies)') if @args > $fn->{maxargs} && !grep { _is_list($_) && !$b->_one_value_call($_) } @args;
    }
    if (defined $fn->{minargs} && !grep { _is_list($_) && !$b->_one_value_call($_) } @args) {
        out('a call of a signature with too few arguments (perl dies)') if @args < $fn->{minargs};
        out('an odd count into a signature\'s slurpy hash (perl dies)') if ( $fn->{slurpy_sigil} // '' ) eq '%' && @args > $fn->{npos} && ( @args - $fn->{npos} ) % 2;
    }
    if ($fn->{list}) {
        # @_ BUILT HERE: the caller's arguments, aliased.
        my $arr = do { local $b->{fn}{arg_call} = $c; local $b->{fn}{alias_writes} = $b->call_writes_args($c); local $b->{fn}{alias_refs} = $b->call_refs_args($c); $b->args_array(@args) };
        $b->self_ok( $c, $fn, $args[0] );
        $b->list_arity($c, $fn, $arr) if ( defined $fn->{maxargs} || $fn->{arity} && $fn->{arity}[2] ) && grep { _is_list($_) && !$b->_one_value_call($_) } @args;
        $b->set_want($c) if $fn->{listret} || $fn->{reads_want};
        return $b->emit_call(op => 'Call', type => '%Slot', inputs => [ $arr, @self ], attr => { fn => $fn->{name} }, site => $c);
    }
    # A LIST AMONG THE ARGUMENTS (`f($x, @$pair)`, `ack($m - 1, ack($m, $n - 1))`):
    # its count is known only when it runs, so the arguments are flattened
    # into one list, a signature's arity checked there (perl's die), and the
    # sub's scalars taken from it by position (trr04). (A call of a sub not
    # known here, one place for it: one value, or a stop -- scalar_arg.)
    my @lists = grep { _is_list($_) && !$b->_one_value_call($_) && !( $_->operation eq 'Call' && $b->_constructs($_) ) } @args;
    out('a call of a sub with a signature of another arity (perl dies)')
        if $fn->{signature} && @args != $fn->{nargs} && !@lists && !( $fn->{arity} && $fn->{arity}[1] < 0 && @args > $fn->{nargs} );
    if ( grep { $_->operation ne 'Call' || $b->_returns_a_list($_) || $fn->{signature} && @args != $fn->{nargs} } @lists ) {
        my %list = map { ( refaddr($_) => 1 ) } @lists;
        my $l = $b->emit(op => 'NewArray', type => '%Array*');
        for my $a (@args) {
            if ( $list{ refaddr($a) } ) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $l, $b->array_of($a) ]) }
            else { $b->emit(op => 'APush', type => 'void', inputs => [ $l, $b->scalar_arg($a) ]) }
        }
        $b->list_arity($c, $fn, $l) if $fn->{signature};
        $b->self_ok( $c, $fn, $args[0] );
        my @pass = map { $b->emit(op => 'AGet', type => '%Slot', inputs => [ $l, $b->emit(op => 'Const', type => 'i64', attr => { value => $_ }) ]) } 0 .. $fn->{nargs} - 1;
        push @pass, @self;
        $b->set_want($c) if $fn->{listret} || $fn->{reads_want};
        return $b->emit_call(op => 'Call', type => '%Slot', inputs => \@pass, attr => { fn => $fn->{name} }, site => $c);
    }
    my @pass = map { $b->scalar_arg($_) } @args;
    push @pass, $b->emit(op => 'Undef', type => '%Slot') while @pass < $fn->{nargs};
    splice @pass, $fn->{nargs};
    push @pass, @self;
    $b->self_ok( $c, $fn, $args[0] );
    $b->set_want($c) if $fn->{listret} || $fn->{reads_want};
    return $b->emit_call(op => 'Call', type => '%Slot', inputs => \@pass, attr => { fn => $fn->{name} }, site => $c);
}

# self_ok($call, $fn, $invocant): A METHOD'S INVOCANT MAY BE NO OBJECT --
# `P->m`, `P::m("P")` -- and perl's method dies of it: after the arguments,
# before its body. With a signature the die is at the method's own line, which
# the wire does not say: a stop by name.
sub self_ok ($b, $c, $fn, $o) {
    return unless $fn->{method_of} && blessed($o) && !_is_self($o);
    my $whole = $c->dispatch_kind eq 'direct' ? 1 : 0;
    my $made = $o->operation eq 'Call' && $b->_constructs($o);
    return if $made && !$whole;
    out('a method called with a list as its invocant') if _is_list($o) && !$made && !$b->_one_value_call($o);
    my $at = $fn->{takes_sig} ? '' : ' at ' . ( $c->file // '-' ) . ' line ' . ( $c->line // 0 ) . ".\n";
    my $site = $b->const_str($at);
    $b->emit(op => 'SelfOk', type => 'i1', inputs => [ $b->scalar_arg($o), ( map { $b->const_str($_) } $fn->{method_of}->@* ), $site ], attr => { whole => $whole });
    $b->after_call;
}

# _is_self($node) -> it is a method's $self.
sub _is_self ($n) { return $n->operation eq 'LexicalAccess' && ( $n->sigil // '' ) eq '$' && ( $n->symbol // '' ) eq 'self' }

# list_arity($call, $fn, $args): a signature's arity checked where the call
# passes a list, its count known only as it runs: perl's die, at the call.
sub list_arity ($b, $c, $fn, $args) {
    my ( $min, $max, $off ) = $fn->{arity}->@*;
    # (a closure's name is its package's, Foo::__ANON__ -- _anon_name)
    my $name = $fn->{pname} =~ /::__ANON__:/ ? $b->_anon_name( $fn->{pname} ) // out('a closure called with a list, in a package the wire does not name') : $fn->{pname};
    $b->emit(op => 'CallAt', type => 'void', inputs => [ $b->const_str( ' at ' . ( $c->file // '-' ) . ' line ' . ( $c->line // 0 ) . ".\n" ) ]);
    $b->emit(op => 'ArgsArity', type => 'i1', inputs => [ $args, $b->const_str($name) ], attr => { min => $min, max => $max, off => $off // 0 });
    $b->after_call;
}

# A GLOB'S CODE SLOT WRITTEN AT RUN TIME (`*name = sub {...}`, `*name =
# \&other`): the sub is put in its package's run-time stash (the run-time MOP
# make_mop builds) there, where it stands -- a call by that name finds it
# from then on (glob_call), as can() and a method call do. A sub of no body
# here, a closure (its cells are not the stash's to hold), a code value in a
# variable, a sub the package also defines by name (calls of that name are
# bound to it), and a local, are refused by name.
# glob_code_writes -> { "Pkg::name" => [ its EntryWrites ] }.
sub glob_code_writes ($b) {
    return $b->{glob_code_writes} //= do {
        my %w;
        for my $n ( grep { $_->operation eq 'EntryWrite' } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) {
            my $t = $n->inputs->[0];
            next unless $t isa Chalk::IR::Node && $t->operation eq 'EntryDef' && ( $t->sigil // '' ) eq '&';
            out('a DESTROY given to a class as the program runs') if $t->symbol eq 'DESTROY';
            push $w{ ( $t->package // 'main' ) . '::' . $t->symbol }->@*, $n;
        }
        \%w;
    };
}

# glob_stashes: at the start, each package whose glob a sub is stored into
# has its run-time stash (make_mop made those of the MOP's classes already).
sub glob_stashes ($b) {
    my %pkg = map { /\A(.*)::[^:]+\z/ ? ( $1 => 1 ) : () } keys $b->glob_code_writes->%*;
    $b->emit(op => 'MopClass', type => 'void', inputs => [ $b->const_str($_) ]) for grep { !$b->{mop_classes}{$_} } sort keys %pkg;
}

# glob_code_write($EntryWrite): the sub put in its package's stash, here.
sub glob_code_write ($b, $s) {
    my ($t, $v) = $s->inputs->@*;
    out('a local of a glob') if $s->can('local') && $s->local;
    my ( $pkg, $name ) = ( $t->package // 'main', $t->symbol );
    my $cls = $b->{mop} ? $b->{mop}->for_class($pkg) : undef;
    out("a glob given a sub where its package defines one by that name ($pkg\::$name)") if $cls && grep { $_->name eq $name } $cls->subs;
    my $sub;
    if ( blessed($v) && $v->operation eq 'AnonSub' ) {
        $sub = $v->sub;
        out('a glob given a closure (its cells are not the stash\'s to hold)')
            if blessed($sub) && $sub->graph && grep { $_->operation eq 'CellParam' } $sub->graph->component;
    }
    elsif ( blessed($v) && $v->operation eq 'Ref' && blessed( $v->inputs->[0] ) && $v->inputs->[0]->operation eq 'Constant'
            && ( $v->inputs->[0]->const_type // '' ) eq 'code' ) {
        my $q = $v->inputs->[0]->value // '';
        my ( $qp, $qs ) = $q =~ /\A(.*)::(\w+)\z/ ? ( $1, $2 ) : ( 'main', $q );
        my $qc = $b->{mop} ? $b->{mop}->for_class($qp) : undef;
        ($sub) = $qc ? grep { $_->name eq $qs && $_->graph } $qc->subs : ();
        out("a glob given a reference to a sub not here ($q)") unless $sub;
    }
    else { out('a glob given a code value held in a variable') }
    out('a glob given a sub of no body here') unless blessed($sub) && $sub->can('graph') && $sub->graph;
    my $fn = $b->func( $sub, "$pkg\::$name" );
    out('a glob given a sub T2 calls other than through its stash') if $fn->{closure} || $fn->{self_arg} || $fn->{direct_only} && !$fn->{arity};
    $b->emit(op => 'MopDef', type => 'void', inputs => [ $b->const_str($pkg), $b->const_str($name) ], attr => { fn => $fn->{name} });
}

# is_glob_call($Call) -> true for a direct call of a name no sub here is
# bound to, whose glob a sub is stored into at run time.
sub is_glob_call ($b, $c) {
    return 0 unless blessed($c) && $c->operation eq 'Call' && ( $c->dispatch_kind // '' ) eq 'direct';
    my $t = $c->target;
    return 0 if blessed($t) && $t->can('graph') && $t->graph;
    return $b->glob_code_writes->{ $c->name // '' } ? 1 : 0;
}

# glob_call($Call) -> a call by name of a sub a glob is given at run time:
# @_ built (aliased), the sub found in its package's run-time stash (or
# perl's die, "Undefined subroutine"), its wrapper called in the call's context.
sub glob_call ($b, $c) {
    out('an & call of a sub a glob is given at run time') if $c->can('shares_args') && $c->shares_args;
    my ( $pkg, $name ) = ( $c->name // '' ) =~ /\A(.*)::([^:]+)\z/ or out('a call of a glob\'s sub of no package');
    # (before the glob is given it, perl runs its package's AUTOLOAD)
    out('a call of a sub a glob is given at run time, in a package with an AUTOLOAD')
        if grep { $_->name eq 'AUTOLOAD' } map { $_->subs } grep { $_->name eq $pkg } $b->{mop}->classes;
    my @args = $c->inputs->@*;
    my $arr = do { local $b->{fn}{arg_call} = $c; local $b->{fn}{alias_writes} = $b->call_writes_args($c); local $b->{fn}{alias_refs} = $b->call_refs_args($c); $b->args_array(@args) };
    $b->set_want($c);
    my $at = ' at ' . ( $c->can('file') ? $c->file // '-' : '-' ) . ' line ' . ( $c->can('line') ? $c->line // 0 : 0 ) . ".\n";
    my $fp = $b->emit(op => 'SubFind', type => 'i8*', inputs => [ $b->const_str($pkg), $b->const_str($name), $b->const_str($at) ]);
    return $b->emit_call(op => 'MCall', type => '%Slot', inputs => [ $fp, $arr ], site => $c);
}

# THE RUN-TIME MOP: perl's classes as data the program holds. Each package is
# a stash (a hash) in @t2_stashes: its subs a method call can find, by name,
# each a code slot (tag 7) holding its wrapper `%Slot (%Array* @_)`; "@ISA" an
# array slot (tag 6) of its parents' names. A method call looks the method up
# from the invocant's class, depth first through @ISA, as perl does.
sub make_mop ($b) {
    my $mop = $b->{mop} // out('a method call with no MOP');
    my %cls = map { ( $_->name => $_ ) } $mop->classes;
    my @classes = @cls{ sort keys %cls };   # by name (a sort block's $b is the builder here)
    # A CLASS OF THE CLASS FEATURE: its methods go in its stash as subs do;
    # its `new` is made where it is called (method_call). ADJUST is not T2's yet.
    # (ADJUST blocks run in the `new` made where it is called)
    my %called = map { ( $_->name =~ s/\A.*:://r => 1 ) }
        grep { $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'method' } _all_nodes($mop, $b->{fn}{ret});
    # A METHOD NAMED AT RUN TIME (`$o->$m`) may be any of them.
    # (`next::method` and its like: each asks for the order of the object's class)
    my $nexts = grep { $_->operation eq 'Call' && ( $_->name // '' ) =~ /::next::method::/ } _all_nodes($mop, $b->{fn}{ret});
    my $dynamic = grep { $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'dynamic_method' } _all_nodes($mop, $b->{fn}{ret});
    # `defined &{EXPR}` may ask of any sub by its name: every one in its stash, as for can().
    $called{can} = 1 if grep { $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'sub_defined' } _all_nodes($mop, $b->{fn}{ret});
    # A HANDLER NAMED BY `use overload` is a method the runtime calls by its
    # name, on any class that may resolve it (audit 8 R25).
    my %ov = map { ( $_->name => { $_->overloads } ) } grep { my %o = $_->overloads; %o } @classes;
    $called{$_} = 1 for map { values %$_ } values %ov;
    $called{DESTROY} = 1 if $b->destroys;
    out('a method named at run time in a program with an AUTOLOAD') if $dynamic && grep { $_->name eq 'AUTOLOAD' } map { ( $_->subs, $_->methods ) } $mop->classes;
    # A TIE'S METHODS are the runtime's to call, by these names.
    $called{$_} = 1 for grep { my $t = $_; grep { $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'binds' } _all_nodes($mop, $b->{fn}{ret}) } qw(TIESCALAR TIEARRAY TIEHASH FETCH STORE FETCHSIZE PUSH POP SHIFT UNSHIFT EXISTS DELETE CLEAR EXTEND STORESIZE FIRSTKEY NEXTKEY);
    # A NAME NO PACKAGE DEFINES is UNIVERSAL's (isa, can, DOES, VERSION), else
    # perl's die ("Can't locate object method"), unless an AUTOLOAD answers.
    my %defined = map { ( $_->name => 1 ) } map { ( $_->subs, $_->methods ) } @classes;
    $defined{new} = 1 if grep { _is_feature_class($_) } @classes;   # made where it is called
    # (A new OF A CLASS KNOWN AT RUN TIME, `$class->new`, a method named at
    # run time or asked for by can(): each class's constructor is in its stash)
    my $new_looked_up = $dynamic || $called{can} || grep {
        $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'method' && ( $_->name // '' ) =~ /(?:\A|::)new\z/
            && !( defined $_->class_name && $cls{ $_->class_name } )
    } _all_nodes($mop, $b->{fn}{ret});
    out("a method no package defines ($_)") for grep { !$defined{$_} && $defined{AUTOLOAD} } sort keys %called;
    out('an AUTOLOAD') if $defined{AUTOLOAD};
    # UNIVERSAL, at the root of every lookup, first: a package of that name here would be wiped.
    out('a UNIVERSAL package of the program\'s own') if $cls{UNIVERSAL};
    $b->emit(op => 'MopUniversal', type => 'void');
    # A SPECIAL CONTAINER'S METAOBJECT CLASS (Chalk::Impl::*, a stash's
    # Chalk::MOP::Class): its stash holds chalk's runtime's functions, built
    # once (Runtime/Impl.ll) -- the program carries none of its code.
    for my $class ( sort keys $b->special_classes->%* ) {
        my $fns = $b->runtime_class($class);
        my $cs = $b->const_str($class);
        $b->emit(op => 'MopClass', type => 'void', inputs => [$cs]);
        $b->{mop_classes}{$class} = 1;
        $b->emit(op => 'MopDef', type => 'void', inputs => [ $cs, $b->const_str($_) ], attr => { fn => $fns->{$_} }) for sort keys %$fns;
    }
    for my $cls (@classes) {
        my $cs = $b->const_str($cls->name);
        $b->emit(op => 'MopClass', type => 'void', inputs => [$cs]);
        $b->{mop_classes}{ $cls->name } = 1;
        $b->emit(op => 'MopIsa', type => 'void', inputs => [ $cs, $b->const_str('@ISA'), $b->const_str($_) ])
            for defined $cls->parent_name && length $cls->parent_name ? $cls->parent_name : ( $cls->parents // [] )->@*;
        # (the order of a class that asks for C3, and for next::method every class's: kept apart from its @ISA)
        my $order = $cls->is_c3 || $nexts ? $cls->c3_order : [];
        my $known = !grep { !defined } $order->@*;
        out( 'a class that asks for C3, whose parents are not known or have no such order (' . $cls->name . ')' ) if $cls->is_c3 && !$known;
        if ($known) {
            my @in = ( $cls->is_c3 ? '@c3' : (), $nexts ? '@next' : () );
            for my $key (@in) {
                $b->emit(op => 'MopIsa', type => 'void', inputs => [ $cs, $b->const_str($key), $b->const_str($_) ]) for $order->@*;
            }
        }
        if ( $new_looked_up && $cls->constructor ) {
            my $fn = $b->func( $cls->constructor, $cls->name . '::new' );
            out('a constructor not taking @_ as a list') unless $fn->{list};
            $b->emit(op => 'MopDef', type => 'void', inputs => [ $cs, $b->const_str('new') ], attr => { fn => $fn->{name} });
        }
        # (A SPECIAL CONTAINER'S METAOBJECT CLASS is chalk's runtime's, never the program's own)
        out( 'the program defines ' . $cls->name . ", which is chalk's own (a container's metaobject)" ) if $b->special_classes->{ $cls->name };
        my %sub = map { ( $_->name => $_ ) } grep { ( $called{can} || $dynamic || $called{ $_->name } ) && $_->graph } ( $cls->subs, $cls->methods );
        for my $sub (@sub{ sort keys %sub }) {
            my $fn = $b->func($sub, $cls->name . '::' . $sub->name);
            out('a sub of a signature T2 checks at its calls, called other than directly') if $fn->{direct_only} && !$fn->{arity};
            out('a closure reading its method\'s fields, in its stash') if $fn->{self_arg};
            $b->emit(op => 'MopDef', type => 'void', inputs => [ $cs, $b->const_str($sub->name) ], attr => { fn => $fn->{name} });
        }
        # AN UNLOADED SUB (a module's, never reached) is in its stash by name,
        # for can(): a call of what can() handed back stops, by name.
        # So is any other code its stash holds: a constant sub has no graph
        # (audit 8 R27, `__PACKAGE__->can("NAME")` of a `use constant`).
        my %code = map { ( $_ => 1 ) } $cls->unloaded,
            grep { my $s = $cls->symbol($_); ref $s eq 'HASH' && $s->{code} } $cls->symbol_names;
        my @unloaded = $called{can} ? grep { !$sub{$_} } sort keys %code : ();
        $b->emit(op => 'MopDef', type => 'void', inputs => [ $cs, $b->const_str($_) ], attr => { fn => '@t2_unloaded' }) for @unloaded;
    }
    # EACH CLASS'S OVERLOADING BY METHOD NAME, in its stash under `(key`, as
    # perl keeps it (t2_ov_set; after the classes: making a stash empties it).
    # (and `((`, that it overloads; `()`, its fallback: "1", or "" for none)
    for my $c (sort keys %ov) {
        $b->emit(op => 'OvSet', type => 'void', inputs => [ $b->const_str($c), $b->const_str("($_"), $b->const_str( $ov{$c}{$_} ) ]) for sort keys $ov{$c}->%*;
        $b->emit(op => 'OvSet', type => 'void', inputs => [ $b->const_str($c), $b->const_str('(('), $b->const_str('1') ]);
        $b->emit(op => 'OvSet', type => 'void', inputs => [ $b->const_str($c), $b->const_str('()'), $b->const_str( $cls{$c}->overload_fallback ? '1' : '' ) ]);
    }
    # EACH PACKAGE'S $VERSION, by its name, for UNIVERSAL::VERSION (after the
    # classes: making a class's stash empties it).
    if ($called{VERSION}) {
        my %pkg = map { ( ( $_->package // 'main' ) => $_ ) }
            grep { $_->operation eq 'EntryDef' && ( $_->sigil // '' ) eq '$' && ( $_->symbol // '' ) eq 'VERSION' && $_->can('package') }
            _all_nodes($mop, $b->{fn}{ret});
        $b->emit(op => 'MopVar', type => 'void', inputs => [ $b->const_str($_) ], attr => { global => $b->global_of( $pkg{$_} ) }) for sort keys %pkg;
    }
}

sub _is_feature_class ($cls) {
    return scalar( $cls->fields ) || scalar( $cls->methods ) || ( $cls->can('is_class') && $cls->is_class );
}

# destroys() -> the program's DESTROYs that do something: its objects are told when they go.
sub destroys ($b) {
    return +( $b->{destroys} //= [
        grep { $_->name eq 'DESTROY' && $_->graph
               && grep { $_->operation !~ /\A(?:Start|MemStart|Return|Constant|ArgsSource|Parameter|Region)\z/ } $_->graph->component }
        map { ( $_->subs, $_->methods ) } $b->{mop} ? $b->{mop}->classes : () ] )->@*;
}

# new_by_wire($cls, $arr, $site) -> a new object of $cls: its constructor from
# the wire (K::new, built from its MOP) called with @_ in $arr -- the class
# name, then each name and value. A class the wire gives none is refused.
sub new_by_wire ($b, $cls, $arr, $site = undef) {
    my $ctor = $cls->constructor // out('a new of ' . $cls->name . ', a class the wire gives no constructor');
    my $fn = $b->func( $ctor, $cls->name . '::new' );
    out('a constructor not taking @_ as a list') unless $fn->{list};
    return $b->emit_call(op => 'Call', type => '%Slot', inputs => [$arr], attr => { fn => $fn->{name} }, ( $site ? ( site => $site ) : () ));
}

# new_with($cls, %arg) -> a new object of $cls made with the named %Slot
# arguments (chalk's start-up making a container's metaobject).
sub new_with ($b, $cls, %arg) {
    my $arr = $b->emit(op => 'NewArgs', type => '%Array*');
    for my $v ( $b->as( $b->const_str( $cls->name ), '%Slot' ), map { ( $b->as( $b->const_str($_), '%Slot' ), $arg{$_} ) } sort keys %arg ) {
        $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $v ]);
    }
    return $b->new_by_wire($cls, $arr);
}

# method_call($Call) -> a method call: @_ built (the invocant first), the
# method looked up from the invocant's class at run time, its wrapper called.
sub method_call ($b, $c) {
    if (( $c->name // '' ) eq 'new' && $b->{mop}) {
        # B::SoN's new of a class of the class feature names its class
        # (class_name), its inputs the named arguments' values.
        my $cn = $c->can('class_name') ? $c->class_name : undef;
        my $cls = defined $cn ? $b->{mop}->for_class($cn) : undef;
        # ITS CONSTRUCTOR FROM THE WIRE (K::new, built from its MOP): called
        # with @_ as perl's new is, the class name first, then the named
        # arguments (B::SoN splits a constant-keyed list onto param_names).
        if ( $cls && _is_feature_class($cls) ) {
            my @in = $c->inputs->@*;
            my @names = +( $c->can('param_names') ? $c->param_names // [] : [] )->@*;
            my $arr;
            if ( @names || !@in ) {   # (one with a list has the class name in it)
                out('a new whose arguments are not name => value') if @names != @in;
                $arr = $b->emit(op => 'NewArgs', type => '%Array*');
                $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $b->as( $b->const_str( $cls->name ), '%Slot' ) ]);
                local $b->{fn}{arg_call} = $c;
                for my $i ( 0 .. $#in ) {
                    $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $b->as( $b->const_str( $names[$i] ), '%Slot' ) ]);
                    $b->push_arg( $arr, $in[$i] );
                }
            }
            else {
                $arr = do { local $b->{fn}{arg_call} = $c; $b->args_array(@in) };
            }
            return $b->new_by_wire($cls, $arr, $c);
        }

    }
    my @args = $c->inputs->@*;
    # `$o->$m(...)`: the method's name is a value, the input after the invocant.
    my $dyn = ( $c->dispatch_kind // '' ) eq 'dynamic_method' ? ( splice @args, 1, 1 ) : undef;
    out('a method named at run time by a list') if $dyn && _is_list($dyn);
    out('a method named at run time in a program that uses parent or base (inheritance the loader drops)')
        if $dyn && ( $Chalk::IR::Loader::USED_MODULES{parent} || $Chalk::IR::Loader::USED_MODULES{base} );
    out('a method call with no invocant') unless @args && blessed($args[0]);
    out('a method call on a list') if _is_list($args[0]);
    # A METHOD OF STDOUT OR STDERR BY NAME: T2 writes each print at once, so autoflush has nothing to do.
    if ( $args[0]->operation eq 'Constant' && $args[0]->stamp_is('Glob') ) {    # static type
        out( ( $dyn ? 'a method named at run time,' : 'the method ' . $c->name ) . ' of a file handle' )
            if $dyn || $c->name ne 'autoflush' || $args[0]->value !~ /\ASTD(?:OUT|ERR)\z/ || $b->_value_read($c);
        $b->value($_) for @args[ 1 .. $#args ];
        return $b->emit( op => 'Undef', type => '%Slot' );
    }
    # @_, the invocant and the arguments, aliased.
    my $arr = do { local $b->{fn}{arg_call} = $c; local $b->{fn}{alias_writes} = $b->call_writes_args($c); local $b->{fn}{alias_refs} = $b->call_refs_args($c); $b->args_array(@args) };
    # (A PLACE invocant is read through its alias, @_'s first, as it is now)
    my $inv = blessed( $args[0] ) && $args[0]->can('place') && $args[0]->place
        ? $b->emit(op => 'AGet', type => '%Slot', inputs => [ $arr, $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }) ])
        : $b->as($b->value($args[0]), '%Slot');

    # (where perl dies -- no class, no method -- a die, an eval's to catch)
    my $at = ' at ' . ( $c->can('file') ? $c->file // '-' : '-' ) . ' line ' . ( $c->can('line') ? $c->line // 0 : 0 ) . ".\n";
    # A QUALIFIED NAME starts its lookup at its package (mode 1); Pkg::SUPER::m
    # at the @ISA of Pkg, the package the call is in (mode 2).
    my ($start, $mode, $m) = ( '', 0, $c->name );
    if ($dyn) { $m = undef }
    elsif ($m =~ /\A(.+)::SUPER::(\w+)\z/) { ( $start, $mode, $m ) = ( $1, 2, $2 ) }
    elsif ($m =~ /\A(.+)::next::method::(\w+)\z/) { ( $start, $mode, $m ) = ( $1, 3, $2 ) }
    elsif ($m =~ /\A(?:next|maybe::next)::\w+\z/) { out("$m") }
    elsif ($m =~ /\A(.+)::(\w+)\z/)     { ( $start, $mode, $m ) = ( $1, 1, $2 ) }
    out('a method name T2 cannot split') if defined $m && $m =~ /::|'/;
    my $mn = $dyn ? $b->emit(op => 'DynName', type => '%Str', inputs => [ $b->as( $b->value($dyn), '%Slot' ) ]) : $b->const_str($m);
    $b->set_want($c);   # whichever sub it finds may return a list (once all it takes is made: a call making that sets its own)
    my $fp = $b->emit(op => 'MResolve', type => 'i8*', attr => { mode => $mode },
        inputs => [ $inv, $mn, $b->const_str($at), $b->const_str($start) ]);
    return $b->emit_call(op => 'MCall', type => '%Slot', inputs => [ $fp, $arr ], site => $c);
}

# @_ ALIASES THE CALLER'S ARGUMENTS (perigrin): a call taking @_ as one
# array is handed an array of aliases (the runtime's t2_new_args) -- each
# argument the caller's own container: its variable, its element, a fresh
# cell for a temporary, a literal as it is (read-only: perl dies on a store).
# A list's elements are each aliased. Reads of @_ go through the alias;
# stores reach the caller.
sub args_array ($b, @args) {
    # (WHERE THE CALL MAY WRITE @_ -- alias_writes, its caller's -- an
    # argument perl aliases and T2 cannot reach is refused)
    local $b->{fn}{walked} = 0;
    my $arr = $b->emit(op => 'NewArgs', type => '%Array*');
    my $writes = $b->{fn}{alias_writes};
    my $at     = ref $writes ? 0 : undef;    # its place in @_, until a list comes before it
    for my $arg (@args) {
        my $many = defined $at && ( _is_list($arg) || $arg->operation eq 'TernaryExpr' );
        # (a list is this argument and any after it)
        local $b->{fn}{alias_writes} = !defined $at ? $writes : $many ? scalar( grep { $_ >= $at } keys %$writes ) : exists $writes->{$at};
        $b->push_arg( $arr, $arg );
        next if !defined $at;
        $at = $many ? undef : $at + 1;
    }
    return $arr;
}

# walked_items(@items) -> the array of aliases a foreach, map or grep walks a
# list written out as. (A `my` AMONG THEM NOT MARKED A PLACE: B::SoN marks each
# one the walk may store into, so this one is only read: its value.)
sub walked_items ($b, @items) {
    my $arr = $b->emit(op => 'NewArgs', type => '%Array*');
    for my $e (@items) {
        if ( $e->operation eq 'LexicalAccess' && !$e->is_location && !_is_list($e) ) { $b->emit(op => 'APushAlias', type => 'void', inputs => [ $arr, $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as( $b->value($e), '%Slot' ) ]) ]) }
        else { $b->push_arg( $arr, $e ) }
    }
    return $arr;
}

# push_arg($arr, $n): one argument put on the @_ being built, a list's every item.
sub push_arg ($b, $arr, $n) {
    # (a ?: is its arm's alias -- of one scalar or a list: alias_list)
    if (_is_list($n) || $n->operation eq 'TernaryExpr') { $b->emit(op => 'AAppendAlias', type => 'void', inputs => [ $arr, $b->alias_list($n) ]) }
    else { $b->emit(op => 'APushAlias', type => 'void', inputs => [ $arr, $b->arg_alias($n) ]) }
}

# _of_args($n) -> @_, or an element of it.
sub _of_args ($n) {
    return blessed($n) && ( $n->operation eq 'ArgsSource'
        || $n->operation eq 'Subscript' && blessed( $n->inputs->[0] ) && $n->inputs->[0]->operation eq 'ArgsSource' );
}
sub _writes_args_in (@n) { return scalar _args_stores(@n)->@* }
# _args_stores(@nodes) -> [those that store into @_ or an element of it]
sub _args_stores (@n) {
    return [ grep {
        my $n = $_;
        my $op = $n->operation;
        $op eq 'Assign' && _of_args( $n->inputs->[0] )
            || $op =~ /\A(?:Ref|RegexSubst|Transliterate|Chomp|Chop)\z/ && _of_args( $n->inputs->[0] )
            # (a 4-argument substr replaces part of its string in place)
            || $op eq 'Call' && ( $n->writes_first_argument || $n->decodes_utf8 || $n->encodes_utf8 )
               && _of_args( _uncoerced( $n->inputs->[0] ) )
    } @n ];   # (a shift, a push: @_ itself changes, no caller's variable)
}
sub _uncoerced ($n) {
    $n = $n->inputs->[0] while blessed($n) && $n->operation eq 'Coerce';
    return $n;
}
# _args_written(@nodes) -> { index => 1 } of the arguments these store into, or
# undef where that is not known: an index not a constant, or @_ itself changed.
sub _args_written (@n) {
    my $stores = _args_stores(@n);
    return {} if !$stores->@*;    # (then a shift moves none of them)
    my %at;
    for my $n ( $stores->@* ) {
        my $to = _uncoerced( $n->inputs->[0] );
        return if $to->operation ne 'Subscript';
        my $i = $to->inputs->[1];
        return if $i->operation ne 'Constant' || $i->value !~ /\A[0-9]+\z/;
        $at{ $i->value } = 1;
    }
    return if grep { $_->operation eq 'Call' && $_->is_builtin && blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq 'ArgsSource' } @n;
    return \%at;
}
# writes_args -> some sub of the program stores into @_ (`$_[N] = ...`, an
# op-assign, a substitution on it) or takes a reference into it: an
# argument perl aliases and T2 would copy is then refused.
sub writes_args ($b) {
    return $b->{writes_args} //= _writes_args_in( _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ),
        map { $_->graph ? $_->graph->component : () } map { $_->methods } $b->{mop} ? $b->{mop}->classes : () );
}

# refs_into_args -> some sub of the program takes a reference to an element of
# its @_ (`\$_[0]`): the caller's own container. (A foreach alias's never made -- its
# deref read as the element -- is none.)
sub _refs_args_in (@n) {
    return scalar grep {
        $_->operation eq 'Ref' && $_->element_subscript && !$_->is_alias_ref && blessed( $_->element_subscript->inputs->[0] )
            && $_->element_subscript->inputs->[0]->operation eq 'ArgsSource'
    } @n;
}
sub refs_into_args ($b) {
    return $b->{refs_into_args} //= _refs_args_in( _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ),
        map { $_->graph ? $_->graph->component : () } map { $_->methods } $b->{mop} ? $b->{mop}->classes : () );
}

# call_targets($Call) -> the subs the call may run: a direct call's sub; a
# method call's, every sub or method of the program of its name (whichever
# class the invocant is); a call of a closure made here, the closure's -- or ()
# where T2 cannot tell: a method named at run time, an AUTOLOAD, one of its
# name with no body here, any other code value.
sub call_targets ($b, $c) {
    my $k = $c->dispatch_kind // '';
    if ( $k eq 'direct' ) {
        my $t = $c->can('target') ? $c->target : undef;
        return blessed($t) && $t->can('graph') && $t->graph ? ($t) : ();
    }
    if ( $k eq 'indirect' && blessed( my $code = $c->inputs->[0] ) ) {
        my $t = $code->operation eq 'AnonSub' ? $code->sub : undef;
        return ($t) if blessed($t) && $t->graph;
    }
    return () unless $k eq 'method' && $b->{mop};
    my $m = ( $c->name // '' ) =~ s/\A.*:://r;
    my $named = $b->{subs_named} //= do {
        my %by;
        push $by{ ( $_->name // '' ) =~ s/\A.*:://r }->@*, $_ for map { ( $_->subs, $_->methods ) } $b->{mop}->classes;
        \%by;
    };
    return () if $named->{AUTOLOAD};
    my @t = ( $named->{$m} // [] )->@*;
    return () if !@t || grep { !( $_->can('graph') && $_->graph ) } @t;
    return @t;
}

# calls_to($sub) -> the program's calls that may run $sub (call_targets); of
# undef, those of a method named at run time. Found once, for every sub.
sub calls_to ($b, $sub) {
    my $by = $b->{calls_to} //= do {
        my %by;
        for my $k ( grep { $_->operation eq 'Call' } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) {
            push $by{''}->@*, $k if ( $k->dispatch_kind // '' ) eq 'dynamic_method';
            push $by{ refaddr($_) }->@*, $k for $b->call_targets($k);
        }
        \%by;
    };
    return ( $by->{ $sub ? refaddr($sub) : '' } // [] )->@*;
}

# takes_aliases($Call) -> a sub it may run sees its caller's variables: it
# reads @_. (One with a signature only copies its arguments.)
sub takes_aliases ($b, $c) {
    my @t = $b->call_targets($c) or return 1;
    return scalar grep { grep { $_->operation eq 'ArgsSource' || $_->is_arg_element } $_->graph->component } @t;
}

# _names_a_place($arg) -> an argument that is the caller's own variable: a
# place, B::SoN's list of them (an AliasList), or a merge of such lists.
sub _names_a_place ($n) {
    return $n->can('place') && $n->place || $n->operation eq 'AliasList'
        || $n->operation eq 'Phi' && !$n->memory && scalar grep { blessed($_) && $_->operation eq 'AliasList' } $n->inputs->@*;
}

# _hands_args_on(@nodes) -> a call among them hands its @_ on (`&g`, `g(@_)`, `g($_[0])`).
sub _hands_args_on (@n) {
    return scalar grep { $_->operation eq 'Call' && $_->is_sub_call && grep { _of_args($_) } $_->inputs->@* } @n;
}

# call_refs_args($Call) -> what it calls may take a reference into its @_:
# a sub it may run does (call_targets), or hands its @_ on where any sub
# does; a call whose subs T2 cannot tell, where any sub does (as
# call_writes_args).
sub call_refs_args ($b, $c) {
    my @t = $b->call_targets($c) or return $b->refs_into_args;
    for my $t (@t) {
        my @gn = $t->graph->component;
        return 1 if _refs_args_in(@gn);
        return $b->refs_into_args if _hands_args_on(@gn);
    }
    return 0;
}

# may_write_args -> the call whose @_ is being built may write it (or the
# list's aliases are stored through: alias_strict).
sub may_write_args ($b) {
    return $b->{fn}{alias_strict} || ( $b->{fn}{alias_writes} // $b->writes_args );
}

# call_writes_args($Call) -> what it calls may write its @_: a sub it may
# run writes it (call_targets), or hands it on (`&g`, `g(@_)`, `g($_[0])`)
# where any sub writes; a call whose subs T2 cannot tell, where any sub writes.
# { index => 1 } where it is known which arguments.
sub call_writes_args ($b, $c) {
    my @t = $b->call_targets($c) or return $b->writes_args;
    my %at;
    for my $t (@t) {
        my @gn = $t->graph->component;
        return 1 if _hands_args_on(@gn) && $b->writes_args;
        my $one = _args_written(@gn) // return 1;
        $at{$_} = 1 for keys %$one;
    }
    return %at ? \%at : 0;
}

# _chosen_alias($n, $type, $arm) -> what $arm->(X) makes, of $type, for the arm
# X the choice $n takes: each made in its own block, so only that one is.
sub _chosen_alias ( $b, $n, $type, $arm ) {
    my ($cond, $then, $else) = $n->inputs->@*;
    my $c = $b->truth($b->value($cond));
    my $from = $b->{fn}{cur};
    my $in_arm = sub ($x) {
        local $b->{fn}{memo} = { $b->{fn}{memo}->%* };
        return $arm->($x);
    };
    my $tb = $b->new_block('then');
    my $tv = $in_arm->($then);
    my $tend = $b->{fn}{cur};
    my $eb = $b->new_block('else');
    my $ev = $in_arm->($else);
    my $eend = $b->{fn}{cur};
    my $jb = $b->new_block('join');
    $from->{term} = [ 'condbr', $c, $tb, $eb ];
    $tend->{term} = [ 'br', $jb ];
    $eend->{term} = [ 'br', $jb ];
    return $b->emit(op => 'Phi', type => $type, inputs => [ $tv, $ev ], attr => { from => [ $tend, $eend ] });
}
# arg_alias($n) -> what @_ holds for a scalar argument: an alias of the
# caller's container (a scalar reference to a variable, an element alias),
# a literal as it is (read-only), else a fresh cell of the value (a
# temporary). One perl aliases and T2 cannot reach is refused where a sub
# may write @_.
sub arg_alias ($b, $n) {
    my $op = $n->operation;
    if ($op eq 'Constant' && ( $n->const_type // '' ) =~ /\A(?:integer|number|string|boolean|undef)\z/) {
        # (WHERE A SUB TAKES A REFERENCE INTO @_ -- `\$_[0]` -- perl's is to the
        # literal itself, read-only: a fresh cell of it is told apart only by
        # a store, so it is one where nothing may store through a reference or
        # into @_; else refused)
        if ( $b->{fn}{alias_refs} // $b->refs_into_args ) {
            if ( $b->{stores_through} //= Chalk::IR::Node::Ref::stores_through( _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) ) {
                # (an item of a list a loop walks: the literal's read-only cell, a store through which dies)
                return $b->ro_literal_ref( $n, $n ) if $b->{fn}{literal_cells};
                out('a literal passed where a sub takes a reference into @_ and a store may go through one (perl\'s literal is read-only)');
            }
            return $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as($b->value($n), '%Slot') ]);
        }
        return $b->as($b->value($n), '%Slot');
    }
    # PERL'S IMMORTAL yes, no or undef (B::SoN's ReadOnly): an alias of one of
    # three read-only cells, as perl's three -- a store through it dies. With
    # if_false, a true value is a new scalar: a fresh cell.
    if ($op eq 'ReadOnly') {
        return $b->emit(op => ( $n->if_false ? 'ROImmIfFalse' : 'ROImm' ), type => '%Slot',
            inputs => [ $b->as( $b->value( $n->inputs->[0] ), '%Slot' ) ]);
    }
    # PERL'S MAGIC LVALUE (B::SoN's Lvalue place, a foreach, map or grep item):
    # a substr's alias -- the variable's cell, the offset and the length, as an
    # LVALUE reference's (t2_lv_alias) -- or $#a's, the array (t2_arylen_alias).
    # (MADE ONCE, where its list is first made: a store through it moves its
    # length and offset, which the list made again for the store's target
    # would forget -- the memo, as a value's)
    if ($op eq 'Lvalue') {
        return $b->{fn}{memo}{ refaddr($n) } //= $b->_lvalue_alias($n);
    }
    if ($op eq 'LexicalAccess' && ( $n->sigil // '' ) eq '$' && $n->is_location) {
        # A READ AT AN OLDER VERSION THAN THE CALL'S, which B::SoN did not
        # pass as a place, is the value it read, as a package scalar's below:
        # `f(--$x, $x--)` hands f $x and the old $x, a copy -- passed as $x
        # itself it was read after the decrement's store (`-1-1` for `-10`,
        # fifth final audit vp94, promotion off).
        my $call = $b->{fn}{arg_call};
        return $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as($b->value($n), '%Slot') ])
            if !$n->place && !$n->shared && blessed( $n->mem_in ) && blessed($call) && blessed( $call->mem_in )
            && refaddr( $n->mem_in ) != refaddr( $call->mem_in );
        return $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->location($n) ]);
    }
    return $b->_chosen_alias( $n, '%Slot', sub ($x) { $b->arg_alias($x) } ) if $op eq 'TernaryExpr' && $n->chooses_a_place;
    # (a captured variable's place: its cell)
    if ($op eq 'CellRead' && $n->place) {
        return $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->value( $n->inputs->[0] ) ]);
    }
    return $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->value($n) ]) if $op eq 'MakeCell' || $op eq 'CellParam';
    if ($n->is_package_scalar) {
        out('a package scalar of no one version passed as an argument') if $b->{unversioned}{ refaddr($n) };
        # A READ AT AN OLDER VERSION THAN THE CALL'S, which B::SoN did not
        # pass as a place, is the value it read, not the variable now:
        # `f($g, $g++)` hands f the old $g, a copy -- passed as $g itself,
        # it was read after the increment's store (`2 2` for `2 1`, audit 2,
        # K6). Made at its version (the chain walk's read-before-kill).
        my $call = $b->{fn}{arg_call};
        return $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as($b->value($n), '%Slot') ])
            if !$n->place && blessed( $n->mem_in ) && blessed($call) && blessed( $call->mem_in )
            && refaddr( $n->mem_in ) != refaddr( $call->mem_in );
        return $b->topic_raw if $b->is_topic($n) && $b->topic_alias;   # (what $_ is now: its alias)
        return $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->scalar_addr($n) ]);
    }
    # (`$$r`'s place: the cell $r refers to; its read makes perl's die where
    # $r is no reference. A name, without strict refs: the package scalar's)
    if ( $op eq 'PostfixDeref' && $n->place ) {
        $b->value($n);
        return $b->emit(op => 'SDerefAlias', type => '%Slot', inputs => [ $b->as( $b->value( $n->inputs->[0] ), '%Slot' ) ],
            attr => { strict => ( $n->strict ? 1 : 0 ), $b->deref_at($n)->%* });
    }
    # (a foreach alias read, B::SoN's ${ \ $a[i] }: the element)
    my $foreach = $op eq 'PostfixDeref' && $n->alias_element;
    $n = $n->alias_element if $foreach;
    # AN ELEMENT OR A FIELD READ AT AN OLDER VERSION THAN THE CALL'S is the
    # value it read, as a variable's above: `my $old = $r->[0]; $r->[0] = $x;
    # $old->m` ran m on $x (T2 took consumers off the wrong node, compiled).
    # (the call's own argument: an item of a list walked around it is its place)
    my $at = $b->{fn}{arg_call};
    return $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as($b->value($n), '%Slot') ])
        if !$foreach && $n->operation =~ /\A(?:Subscript|FieldAccess)\z/ && !$n->place && blessed( $n->mem_in )
        && blessed($at) && blessed( $at->mem_in ) && refaddr( $n->mem_in ) != refaddr( $at->mem_in )
        && grep { blessed($_) && refaddr($_) == refaddr($n) } $at->inputs->@*;
    # A READ THROUGH AN ELEMENT REFERENCE T2 MAKES -- a foreach alias's,
    # `${ exists $a[i] ? \$a[i] : undef }`, or B::SoN's guard of it again
    # around the read -- is the element: its cell, the reference itself.
    if ( my $r = _element_ref_read($n) ) {
        return $b->emit(op => 'AliasOf', type => '%Slot', inputs => [ $b->as( $b->value($r), '%Slot' ) ]);
    }
    if ($n->operation eq 'Subscript' && !$b->{fn}{args}{ refaddr($n) }) {
        my ($c, $k) = $n->inputs->@[0, 1];
        out('an element of an array B::SoN reads at no version, aliased where it may be written')
            if $b->may_write_args && _folded($c);
        if (( $n->can('kind') ? $n->kind // 'array' : 'array' ) eq 'hash') {
            my $key = $b->hash_key($k);
            return $b->emit(op => ( $n->can('vivify') && $n->vivify ? 'ElvHViv' : 'ElvH' ), type => '%Slot', inputs => [ $b->hash_of($c), $key ]);
        }
        my $ix = $b->as($b->value($k), 'i64');
        # (AN ELEMENT OF A LIST WRITTEN OUT -- a foreach's over `($x, @a[1, 2])`,
        # `f()`, `lc $x` -- is the element of the array the loop's reads read,
        # list_read_array: its item's alias where the list holds places, the
        # list's own value where it holds temporaries. One list, one array:
        # built again for the argument, a sub writing $_[0] wrote another copy
        # and the body read the old value -- audit 14, X2)
        # (through an element: where @_ may be written, the array it holds --
        # one undef there stops, perl's call makes one; else read as an
        # element is, through undef undef)
        my $arr = blessed($c) && ( $c->operation eq 'Slice'
                || $c->operation eq 'ArrayLiteral' && !defined $c->symbol && _is_list($c) ) ? do {
                # (a foreach's list, taken once -- see _value -- where the sub writes no @_)
                my $key = 'foreach-list:' . refaddr($c);
                $foreach && $b->{fn}{memo}{$key} && !$b->may_write_args ? $b->{fn}{memo}{$key}
                    : do { my $l = $b->list_read_array($c, 1); $b->{fn}{memo}{$key} //= $l if $foreach && !$b->may_write_args; $l } }   # static type
            : do { local $b->{fn}{ $b->may_write_args ? 'writing' : 'elem_read' } = 1; $b->array_of($c) };
        return $b->emit(op => ( $n->can('vivify') && $n->vivify ? 'ElvAViv' : 'ElvA' ), type => '%Slot', inputs => [ $arr, $ix ]);
    }
    if ($n->operation eq 'FieldAccess' && ( $b->field_of($n) )[1] eq '$') {
        my $self = $b->{fn}{self} // out('a field outside a method');
        return $b->emit(op => 'ElvH', type => '%Slot', inputs => [ $self, $b->const_str( ( $b->field_of($n) )[0] ) ]);
    }
    # A VALUE MADE HERE: a temporary, a fresh cell the callee may write.
    # (one perl would alias -- a `my` T2 holds as a value, an argument this
    # sub took by value, a choice of variables, a deref -- refused where a
    # sub writes @_)
    out('an argument perl aliases (' . $n->operation . ') passed where a sub writes @_')
        if $b->may_write_args && ( $n->operation =~ /\A(?:LexicalAccess|TernaryExpr|PostfixDeref|Assign|Subscript|And|Or|DefinedOr|Phi)\z/ );
    return $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as($b->value($n), '%Slot') ]);
}

# _lvalue_alias($Lvalue) -> the alias of perl's magic lvalue (arg_alias): a
# substr's -- the variable's cell, the offset and the length, as an LVALUE
# reference's (t2_lv_alias) -- or $#a's, the array (t2_arylen_alias).
sub _lvalue_alias ($b, $n) {
    if ( $n->kind eq 'substr' ) {
        my ( $var, $off, $len ) = $n->inputs->@*;
        $var = $var->inputs->[0] while blessed($var) && $var->operation eq 'Coerce';
        out('a magic lvalue of a `my` made anew each pass that T2 keeps one of') if $b->fresh_var($var);
        return $b->emit(op => 'LvAlias', type => '%Slot',
            inputs => [ $b->lvalue_cell( $var, 'a substr alias' ), $b->as( $b->value($off), '%Slot' ), $b->as( $b->value($len), '%Slot' ) ]);
    }
    return $b->emit(op => 'ArylenAlias', type => '%Slot', inputs => [ do { local $b->{fn}{writing} = 1; $b->array_of( $n->inputs->[0] ) } ])
        if $n->kind eq 'arylen';
    out( 'a magic lvalue of kind ' . $n->kind );
}

# _element_ref_read($n) -> the element reference $n reads through (a Ref, or
# the foreach alias's guard of one), or undef: $n is `${ R }` of it, or
# `c ? ${ R } : undef` where R is guarded by that same c.
sub _element_ref_read ($n) {
    return undef unless blessed($n);
    if ( $n->operation eq 'TernaryExpr' ) {
        my ( $c, $d, $u ) = $n->inputs->@*;
        my $r = _element_ref_read($d) or return undef;
        return undef unless $r->operation eq 'TernaryExpr' && blessed( $r->inputs->[0] ) && blessed($c) && refaddr( $r->inputs->[0] ) == refaddr($c);
        # (its other arm: undef, or the element read -- none there)
        my $s = $r->inputs->[1]->element_subscript;
        return $r if blessed($u) && ( $u->operation eq 'Constant' && ( $u->const_type // '' ) eq 'undef'
            || $u->operation eq 'Subscript' && ( $u->kind // '' ) eq 'array'
               && refaddr( $u->inputs->[0] ) == refaddr( $s->inputs->[0] ) && refaddr( $u->inputs->[1] ) == refaddr( $s->inputs->[1] ) );
        return undef;
    }
    return undef unless $n->operation eq 'PostfixDeref' && ( $n->sigil // '' ) eq '$';
    my $r = $n->inputs->[0];
    return $r if blessed($r) && $r->operation eq 'Ref' && ( $r->element_subscript || $r->hash_element_subscript );
    return $r if blessed($r) && $r->operation eq 'TernaryExpr' && blessed( $r->inputs->[1] ) && $r->inputs->[1]->operation eq 'Ref'
        && $r->inputs->[1]->element_subscript && Chalk::IR::Node::Ref::_guards( $r, $r->inputs->[1] );
    return undef;
}

# _of_no_args($r) -> the element reference $r (from _element_ref_read) is to
# an element of what is not @_.
sub _of_no_args ($r) {
    return 0 unless blessed($r);
    my $ref = $r->operation eq 'TernaryExpr' ? $r->inputs->[1] : $r;
    my $s = $ref->element_subscript // $ref->hash_element_subscript // return 0;
    return _of_args( $s->inputs->[0] ) ? 0 : 1;
}

# _folded($aggregate) -> a named array or hash B::SoN reads at no memory
# version anywhere: one it takes for never written, every read of it folded
# to what it was made with -- a store through an alias of its elements (a
# slice handed to a call, a foreach over a list of it) never seen after.
sub _folded ($n) {
    return 0 unless blessed($n) && $n->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && defined $n->symbol;
    return !grep { my $u = $_; blessed($u) && ( blessed( $u->mem_in ) || grep { blessed($_) && $_->is_memory_version } $u->inputs->@* ) } ( $n->consumers // [] )->@*;
}

# alias_list($n) -> an array whose elements an @_ aliases (AAppendAlias): an
# array itself (each element aliased), or an @_ of the list's own aliases --
# a list written out, a choice of lists, a slice. A list made here (a map's,
# a sort's, a call's) is copied: perl's own may be aliases (grep, sort), so
# it is refused where a sub writes @_.
# _map_list($n) -> true for a map's list -- its loop's merge of () and map's
# ListAppends: copies, perl's map handing on copies of what its block gives
# (grep hands on the items themselves).
sub _map_list ($n) {
    return blessed($n) && $n->operation eq 'Phi' && blessed( $n->region ) && $n->region->operation eq 'Loop'
        && !grep { !( blessed($_) && ( $_->operation eq 'ArrayLiteral' && !$_->inputs->@* && !defined $_->symbol
                                       || $_->operation eq 'ListAppend' && ( ( $_->can('collector') ? $_->collector : undef ) // '' ) eq 'map' ) ) } $n->inputs->@*;
}

sub alias_list ($b, $n) {
    my $op = $n->operation;
    out('an array B::SoN reads at no version, aliased where it may be written')
        if $b->may_write_args && _folded($n);
    # (an array through an element -- `f(@$_)`, `f(@{$h{l}})` -- is the one
    # it holds: perl's call makes it one, T2's stops where it is none)
    return do { local $b->{fn}{writing} = 1; $b->array_of($n) } if $op eq 'ArgsSource' || $op eq 'ArrayLiteral' && defined $n->symbol
        || $n->is_my_array || $n->is_array_deref || $n->is_argv
        || $op eq 'FieldAccess' && ( $b->field_of($n) )[1] eq '@';
    # (a package array read at a version is a copy: its own elements here)
    return $b->pkg_agg($n) if $n->is_package_aggregate && $n->sigil eq '@';
    # (ONE MADE ALREADY, holding its aliases -- a foreach's, before its loop --
    # is them: listed again after a delete in the body, it had lost the value)
    if ( my $made = _holds_aliases($n) && $b->{fn}{memo}{ refaddr($n) } ) { return $made }
    return $b->value($n) if $op eq 'AliasList';   # (its scalars already)
    if ($op eq 'ArrayLiteral' && _is_list($n)) {
        my @items = grep { blessed($_) } $n->inputs->@*;
        return $b->{fn}{walked} ? $b->walked_items(@items) : $b->args_array(@items);
    }
    if ($op eq 'TernaryExpr') {
        if ( my $made = $b->{fn}{memo}{ 'items:' . refaddr($n) } ) { return $made }   # (settle_read)
        return $b->_chosen_alias( $n, '%Array*',
            sub ($x) { _is_list($x) ? $b->alias_list($x) : $b->{fn}{walked} ? $b->walked_items($x) : $b->args_array($x) } );
    }
    # A LIST SLICE, `(LIST)[...]`: a copy of each item it names. perl's are
    # aliases (of sort's and grep's items, the array's own): refused where
    # they may be written.
    if ( $op eq 'Slice' && defined $n->index_count ) {
        out('a list slice aliased where it may be written') if $b->may_write_args;
        return $b->value($n);
    }
    # A SLICE: an alias of each element it names (`g($_) for @n[1 .. 2]`).
    if ($op eq 'Slice') {
        $b->list_only($n, 'a slice');
        my @ix = grep { blessed($_) } $n->inputs->@*;
        my $src = pop @ix;
        out('a slice of an array B::SoN reads at no version, aliased where it may be written')
            if $b->may_write_args && _folded($src);
        my $list = $b->emit(op => 'NewArray', type => '%Array*');
        for my $e (@ix) {
            if (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $b->array_of($e) ]) }
            else { $b->emit(op => 'APush', type => 'void', inputs => [ $list, $b->as($b->value($e), '%Slot') ]) }
        }
        my $kind = $n->kind // '';
        return $b->emit(op => 'HSliceAlias', type => '%Array*', inputs => [ $b->hash_of($src), $list ]) if $kind eq 'hash';
        out("a slice of kind $kind") unless $kind eq 'array';
        my $arr = do { local $b->{fn}{ $b->may_write_args ? 'writing' : 'elem_read' } = 1; $b->array_of($src) };
        return $b->emit(op => 'ASliceAlias', type => '%Array*', inputs => [ $arr, $list ]);
    }
    # `values %h`: AN ALIAS OF EACH VALUE, in its keys' order (perl's values
    # are the hash's own scalars): the hash's slice by its own keys.
    if ( $op eq 'Call' && ( $n->lists_a_hash // '' ) eq 'values' ) {
        my $in0 = $n->inputs->[0];
        my $h = blessed($in0) && $in0->operation eq 'PostfixDeref' && ( $in0->sigil // '' ) eq '%' && !$in0->copy
            ? $b->emit(op => 'HDerefR', type => '%Slot', inputs => [ $b->whole_hash($in0, $b->as($b->value( $in0->inputs->[0] ), '%Slot')) ])
            : $b->hash_of($in0);
        return $b->emit(op => 'HSliceAlias', type => '%Array*', inputs => [ $h, $b->emit(op => 'HKeys', type => '%Array*', inputs => [$h]) ]);
    }
    # A SORT'S OR A REVERSE'S an AliasList names: its operands' aliases, in its
    # order. (HANDED TO A CALL -- `w(sort @a)` -- B::SoN reads @a after it as it
    # was before: refused below where the sub may write it.)
    return $b->hash_value( $n, $op, 1 )
        if $op eq 'Call' && $n->reorders_list && $b->{fn}{of_alias_list} && !Chalk::IR::Node::AliasList::_makes_its_scalars($n);
    # (A LIST A SUB RETURNS is of copies, temporaries none else holds -- not an
    # :lvalue sub's, whose list is its variables: its array, aliased, is them)
    if ( $op eq 'Call' && $n->is_sub_call && $b->may_write_args ) {
        my @t = $b->call_targets($n);
        return $b->array_of($n) if @t && !grep { $_->can('lvalue') && $_->lvalue } @t;
    }
    # (A LIST A LOOP BUILT, walked itself, an item at a time -- `for @l ? @l :
    # @m`: a grep's keeps its items' places where the walk may store into one
    # (B::SoN); a `my` array filled by one is its own. Handed to a call
    # whole, the wire does not say which.)
    return $b->array_of($n) if _map_list($n) || $op eq 'Phi' && $b->{fn}{walked} || Chalk::IR::Node::AliasList::_makes_its_scalars($n);
    # (nor a sort's or reverse's own operand, a grep's list of its items' places)
    return $b->array_of($n) if $op eq 'Phi' && $b->{fn}{of_alias_list} && !$b->{fn}{places_read_out}{ refaddr($n) }
        && grep { blessed($_) && $_->operation eq 'ListAppend' && ( $_->collector // '' ) eq 'grep' && $b->grep_of_places($_) } $n->inputs->@*;
    out('a list perl may alias (' . $op . ') passed where a sub writes @_') if $b->may_write_args;
    return $b->array_of($n);
}

# scalar_arg($n) -> a positional argument's %Slot. A call in list context
# (an argument is one) of a sub returning one value is that value; one that
# may return a list (a method, a list return) must give one element -- a
# stop at run time if it gives another number (perl passes them all). A
# list (an array) is refused: positional subs take scalars.
sub scalar_arg ($b, $n) {
    return $b->as($b->value($n), '%Slot') unless _is_list($n);
    out('a call passing a list') unless $n->operation eq 'Call';
    if (( $n->dispatch_kind // '' ) eq 'direct' && !$b->is_glob_call($n) && ( ( $n->name // '' ) !~ /__(?:ANON|EVAL)__/ || $b->plain_anon($n) )) {
        my $r = $b->value($n);
        my $t = $n->target;
        my $fn = blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
        out('a list from a call of no sub T2 made') unless $fn;
        return $r unless $fn->{listret};
        out('a list a call returns passed to a sub taking scalars');
    }
    return $b->value($n) if $b->_constructs($n);   # a class's new: its object
    return $b->emit(op => 'OneOf', type => '%Slot', inputs => [ $b->array_of($n) ]);
}

# _returns_a_list($n) -> a direct call, in list context, of a sub T2 made
# that returns a list (scalar_arg refuses it: its count is not one).
# _one_value_call($n) -> a call of a sub T2 made that returns no list: in a
# list, one value.
sub _one_value_call ($b, $n) {
    return 0 unless blessed($n) && $n->operation eq 'Call' && $n->is_sub_call && ( $n->dispatch_kind // '' ) eq 'direct'
        && !$b->is_glob_call($n) && ( ( $n->name // '' ) !~ /__(?:ANON|EVAL)__/ || $b->plain_anon($n) );
    my $t = $n->target;
    my $fn = blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
    return $fn && !$fn->{listret} ? 1 : 0;
}

sub _returns_a_list ($b, $n) {
    return 0 unless blessed($n) && $n->operation eq 'Call' && _is_list($n) && ( $n->dispatch_kind // '' ) eq 'direct'
        && !$b->is_glob_call($n) && ( ( $n->name // '' ) !~ /__(?:ANON|EVAL)__/ || $b->plain_anon($n) );
    my $t = $n->target;
    my $fn = blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
    return $fn && $fn->{listret} ? 1 : 0;
}

# _constructs($Call) -> true for a class's `new` made where it is called.
sub _constructs ($b, $c) {
    return 0 unless ( $c->name // '' ) eq 'new' && $b->{mop};
    my $cn = $c->can('class_name') ? $c->class_name : undef;
    my $cls = defined $cn ? $b->{mop}->for_class($cn) : undef;
    return $cls && _is_feature_class($cls) ? 1 : 0;
}

# as_list($n) -> an %Array* of $n in list context: a list's own, or one of
# the one value.
sub as_list ($b, $n) {
    return $b->array_of($n) if blessed($n) && ( _is_list($n) || $b->type_of($n) eq '%Array*' );
    my $a = $b->emit(op => 'NewArray', type => '%Array*');
    $b->emit(op => 'APush', type => 'void', inputs => [ $a, $b->as($b->value($n), '%Slot') ]);
    return $a;
}

# set_want($Call): the caller's context, for a sub returning a list.
sub set_want ($b, $c) {
    if ($b->{fn}{tail} && ( ( $b->{fn}{tail}{call} // 0 ) == refaddr($c) || $b->{fn}{tail}{calls}{ refaddr($c) } )) {   # handed on from this sub's caller
        return $b->emit(op => 'SetWant', type => 'void', inputs => [ $b->{fn}{tail}{want}, ( $b->{fn}{tail}{void} // () ) ]);
    }
    # (a returned list's last item: its context is this sub's)
    return $b->emit(op => 'SetWant', type => 'void', inputs => $b->{fn}{fn_ctx}) if _of_both_faces($c) && $b->{fn}{fn_ctx};
    my $fn = blessed( $c->target ) ? $b->{funcs}{ refaddr( $c->target ) } : undef;
    out('a call not in list context of a sub\'s list-context copy') if $fn && $fn->{list_copy} && !_list_use($c);
    my $stated = ( $c->can('want') ? $c->want : undef ) // '';
    my $list = _list_use($c);
    # A SUB THAT READS wantarray sees the context perl called it in: the one
    # B::SoN states, not one guessed from the value's uses (`$x ? f() : 0` in
    # a list -- uuc94). With none stated (one call, the two faces of a
    # returned list -- uuc103) it is refused.
    # (where no sub made reads wantarray, the context only picks how a value
    # is held: the uses' guess, as before -- ttn123)
    if ( $fn && $fn->{reads_want} && $b->{wantarray_seen} ) {
        # (`want: caller` in a sub: the context this sub was called in, handed on)
        # (and so is a returned list's last item, its scalar reading: scalar_face)
        return $b->emit(op => 'SetWant', type => 'void', inputs => $b->{fn}{fn_ctx})
            if ( $stated eq 'caller' || $stated eq '' && ( $b->{fn}{scalar_face} // 0 ) == refaddr($c) ) && $b->{fn}{fn_ctx} && !$fn->{listret};
        out('a call of a sub that reads wantarray, in a context the wire does not state') unless $stated =~ /\A(?:list|scalar|void)\z/;
        my $l = $stated eq 'list' ? 1 : 0;
        out('a call of a sub returning a list, in a context its uses do not agree with') if $fn->{listret} && $l != $list;
        $list = $l;
    }
    my $w = $b->emit(op => 'Const', type => 'i1', attr => { value => $list });
    my $void = $b->emit(op => 'Const', type => 'i1', attr => { value => $stated eq 'void' ? 1 : 0 });
    $b->emit(op => 'SetWant', type => 'void', inputs => [ $w, $void ]);
}

# _reads_a_field($graph, \%seen) -> true for one that reads a field, itself or
# in a closure it makes (which needs the object from it).
sub _reads_a_field ( $g, $seen ) {
    return 0 if $seen->{ refaddr($g) }++;
    for my $n ( $g->component ) {
        return 1 if $n->operation eq 'FieldAccess';
        my $s = $n->operation eq 'AnonSub' ? $n->sub : $n->operation eq 'Call' && ( $n->name // '' ) =~ /::__ANON__/ ? $n->target : undef;
        return 1 if blessed($s) && $s->can('graph') && $s->graph && _reads_a_field( $s->graph, $seen );
    }
    return 0;
}

# code_value($AnonSub) -> a code value (%Slot tag 8): its function's wrapper
# and the cells it captured, in its CellParam order.
sub code_value ($b, $a) {
    # (an AnonSub of the program may hold no sub; a direct call of it names one)
    my ($called) = grep { $_->operation eq 'Call' && ( $_->name // '' ) eq ( $a->name // '' ) && blessed( $_->can('target') ? $_->target : undef ) }
        +($b->{fn}{own_nodes} // [])->@*;
    my $sub = $a->sub // ( $called ? $called->target : undef );
    out('a closure of no sub') unless blessed($sub) && $sub->can('graph') && $sub->graph;
    out('a closure called directly and as a code value') if $b->{funcs}{ refaddr($sub) } && !$b->{funcs}{ refaddr($sub) }{closure};
    # (its cells by the name of what each captures, for a `my` aggregate's)
    # (one this closure was handed itself, its CellParam, is handed on)
    my %cells = map {
        my $c = ( $a->inputs->@* )[$_];
        my $n = !blessed($c) ? undef : $c->operation eq 'CellParam' ? $c->name : $c->can('cell_name') ? $c->cell_name : undef;
        defined $n ? ( $n => $_ ) : ()
    } 0 .. $a->inputs->$#*;
    my $fn = $b->func($sub, $a->name // 'anon', closure => 1, cells => \%cells, captures => scalar grep { blessed($_) } $a->inputs->@*);
    my @cells = map { $b->value($_) } grep { blessed($_) } $a->inputs->@*;
    out('a closure capturing what is not a cell') if grep { $_->type ne '%Slot*' } @cells;
    # (ONE READING ITS METHOD'S FIELDS holds the object too, its last cell)
    if ( $fn->{env_self} ) {
        my $self = $b->{fn}{self} // out('a closure reading its method\'s fields, made outside a method');
        push @cells, my $c = $b->emit(op => 'HeapCell', type => '%Slot*', attr => { name => '$self' });
        $b->emit(op => 'Store', type => 'void', inputs => [ $self, $c ]);
    }
    my $n = $b->emit(op => 'Const', type => 'i64', attr => { value => scalar @cells });
    my $env = $b->emit(op => 'EnvNew', type => '%Slot**', inputs => [$n]);
    for my $i (0 .. $#cells) {
        my $ix = $b->emit(op => 'Const', type => 'i64', attr => { value => $i });
        $b->emit(op => 'EnvSet', type => 'void', inputs => [ $env, $ix, $cells[$i] ]);
    }
    # ONE CODE VALUE PER SITE for a sub that closes over nothing -- no cell, no
    # field (B::SoN puts every captured lexical in a cell): perl clones only a
    # closure (audit 8 R20).
    return $b->emit(op => 'CodeNew', type => '%Slot', inputs => [$env], attr => { fn => $fn->{name}, ( !@cells ? ( once => 1 ) : () ) });
}

# code_ref($Constant) -> `\&name`: the named sub's one code value (tag 8),
# its wrapper through the stash's trampoline, as can() makes it. A sub the program
# does not define here (XS, perl's own, one never loaded) is refused.
sub code_ref ($b, $c) {
    my $q = $c->value // out('a code reference of no name');
    my ($pkg, $short) = $q =~ /\A(.*)::(\w+)\z/ ? ( $1, $2 ) : ( 'main', $q );
    my $cls = $b->{mop} ? $b->{mop}->for_class($pkg) : undef;
    my ($sub) = $cls ? grep { $_->name eq $short && $_->graph } $cls->subs : ();
    out("a reference to a sub not here ($q)") unless $sub;
    my $fn = $b->func($sub, $q);
    out("a reference to a closure's sub ($q)") if $fn->{closure};
    $fn->{coderef} = 1;   # (its wrapper checks no arity: a code value's call site is not kept)
    # ONE CODE VALUE PER SUB, the one can() hands back (audit 7, V8).
    return $b->emit(op => 'CodeNamed', type => '%Slot', attr => { fn => $fn->{name} });
}

# code_call($Call, $code, @args) -> calling a code value: @_ built (lists
# flattened), its function found (a stop if it is no code), called with its
# cells, in the call's context.
# _code_held($code, \@all) -> [ the AnonSubs a code value may be ], or undef:
# any. A closure itself; or a variable (read, or through its cell) every
# access of whose name, anywhere, is a store of a closure, a capture, or a
# call's code -- a copy, a reference, a list assign, a captured write or a
# parameter may carry another, so is any.
sub _code_held ($code, $all) {
    return [$code] if $code->operation eq 'AnonSub';
    my $c = $code->operation eq 'CellRead' ? $code->inputs->[0] : $code;
    return undef unless blessed($c);
    my $n = $c->operation eq 'MakeCell' ? $c->cell_name
          : $c->operation =~ /\A(?:CellParam|LexicalAccess)\z/ ? $c->name : undef;
    return undef unless defined $n && $n =~ /\A\$/;
    my $code_of = sub ($u, $x) { $u->operation eq 'Call' && ( $u->dispatch_kind // '' ) eq 'indirect' && $u->inputs->[0] == $x };
    my @held;
    for my $x ( grep { $_->operation =~ /\A(?:LexicalAccess|MakeCell|CellParam|CellRead)\z/ } @$all ) {
        my $nm = $x->operation eq 'MakeCell' ? $x->cell_name : $x->operation eq 'CellRead' ? undef : $x->name;
        if ( $x->operation eq 'CellRead' ) {
            my $s = $x->inputs->[0];
            next unless blessed($s) && ( ( $s->operation eq 'MakeCell' ? $s->cell_name : $s->can('name') ? $s->name : '' ) // '' ) eq $n;
        }
        else { next unless ( $nm // '' ) eq $n }
        return undef if $x->operation eq 'MakeCell' && $x->captured_written;
        for my $u ( grep { blessed($_) } ( $x->consumers // [] )->@* ) {
            next unless grep { blessed($_) && $_ == $x } $u->inputs->@*;   # (its memory version only)
            # (a cell made on the chain: a Loop's or Region's way in, a memory Phi's version)
            next if $u->operation =~ /\A(?:Loop|Region)\z/ || $u->operation eq 'Phi' && $u->is_memory_version;
            next if $code_of->( $u, $x ) || $u->operation =~ /\A(?:MakeCell|AnonSub|CellRead)\z/ && $x->operation ne 'CellRead';
            if ( $u->operation eq 'Assign' && !defined $u->targets && $u->inputs->[0] == $x
                    && blessed( $u->inputs->[1] ) && $u->inputs->[1]->operation eq 'AnonSub' ) {
                push @held, $u->inputs->[1];
                next;
            }
            return undef;
        }
    }
    return @held ? \@held : undef;
}

sub code_call ($b, $c, $code, @args) {
    my $at = $b->const_str( ' at ' . ( $c->can('file') ? $c->file // '-' : '-' ) . ' line ' . ( $c->can('line') ? $c->line // 0 : 0 ) . ".\n" );
    # `&$code;` IS CALLED WITH THE CALLER'S OWN @_ (the same array): the
    # caller must take @_ as an array.
    if ($c->can('shares_args') && $c->shares_args) {
        out('an & call of a code value sharing @_ of a sub not taking it as a list') unless $b->{fn}{argsarr};
        $b->set_want($c);
        $b->emit(op => 'CallAt', type => 'void', inputs => [ $at ]);
        return $b->emit_call(op => 'CallCode', type => '%Slot', inputs => [ $code, $b->{fn}{argsarr} ], site => $c);
    }
    my $arr = do { local $b->{fn}{arg_call} = $c; local $b->{fn}{alias_writes} = $b->call_writes_args($c); local $b->{fn}{alias_refs} = $b->call_refs_args($c); $b->args_array(@args) };
    $b->set_want($c);
    $b->emit(op => 'CallAt', type => 'void', inputs => [ $at ]);
    return $b->emit_call(op => 'CallCode', type => '%Slot', inputs => [ $code, $arr ], site => $c);
}

# _anon_name($b, $name) -> perl's name of a closure (`Foo::__ANON__`), from its
# body's (`Foo::mk::__ANON__:3:2`), or undef: one in the file's own code, where
# that changes package, is in a package the wire does not say.
# shortcut: a sub named into another package (`sub Foo::f` in main) gives its
# closures Foo, perl main; the wire must name a closure's package to tell.
sub _anon_name ($b, $name) {
    my ($in) = $name =~ /\A(.+?)::__ANON__:/ or return undef;
    my ($pkg, $sub) = $in =~ /\A(.+)::(\w+)\z/ or return undef;
    return undef if $sub =~ /\A(?:__\w+__|BEGIN|UNITCHECK|CHECK|INIT|END)\z/
        && ( $in ne 'main::__PROGRAM__' || !$b->{root_ret}
             || grep { $_->operation eq 'PackageMark' } Chalk::IR::Graph::program_nodes( $b->{root_ret} ) );
    return "${pkg}::__ANON__";
}

# func($sub, $name) -> the T2 function a sub is: `%Slot (%Slot args...)`, its
# body built in its own blocks, made before them so a call of itself finds it.
sub func ($b, $sub, $name, %o) {
    my $closure = $o{closure};
    # ONE FUNCTION PER SUB: a method's name is not its package's (two
    # classes' `hi` are two subs).
    return $b->{funcs}{ refaddr($sub) } if $b->{funcs}{ refaddr($sub) };
    local $SCALAR_COPY = ( $sub->can('context') ? $sub->context // '' : '' ) eq 'scalar';
    my $g = $sub->graph;
    my $ret = $g->returns->[0];
    out("sub $name has no Return") unless blessed($ret) && $ret->operation eq 'Return';
    # EXACTLY ONE: a graph's returns are found by a walk of its nodes, in no
    # fixed order -- of two Returns, "the first" would be either.
    out("sub $name has more than one Return") if ( grep { blessed($_) && $_->operation eq 'Return' } $g->returns->@* ) > 1;
    # (T1's integer intervals over its body, where the analysis has not run)
    Chalk::IR::Analysis::Ranges::integer_intervals( $g->returns->@* );
    # A LIST RETURN: B::SoN's Return(list, scalar) -- the list, and what the
    # sub gives in scalar context (its last, a count, undef). The caller's
    # context (@t2_want, set before the call) picks one.
    my $valueless = $ret->can('valueless') && $ret->valueless;   # `()`, a bare return
    # `return values %h` (keys too): one input, B::SoN's, in the caller's
    # context -- the list, or its count. A list return as well.
    # (a field's sigil is its class's to say: _whole asks the node)
    $_->set_shape( 'sigil', ( $b->field_of($_) )[1] ) for grep { $_->operation eq 'FieldAccess' } $g->component;
    my $hkv = $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && $ret->inputs->[0]->operation eq 'Call'
        && $ret->inputs->[0]->lists_a_hash
        && ( $ret->inputs->[0]->can('want') ? $ret->inputs->[0]->want // '' : '' ) ne 'scalar'   # `scalar(keys %h)`: a count always
        ? $ret->inputs->[0] : undef;

    # `return /x/` (a match its last statement, in its caller's context: a
    # List): its groups in a list, its truth in a scalar.
    my $mret = $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && $ret->inputs->[0]->operation =~ /\A(?:RegexMatch|Match)\z/
        && _is_list( $ret->inputs->[0] ) ? $ret->inputs->[0] : undef;
    # A LIST-CONTEXT COPY OF A SUB (Chalk::IR::Loader's CONTEXT_COPY: its
    # caller's-context eval made a list one) returning a list: only a call in
    # list context runs it, and its value is that list.
    my $ctxlist = ( $sub->can('context') ? $sub->context // '' : '' ) eq 'list'
        && $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && _is_list( $ret->inputs->[0] )
        ? $ret->inputs->[0] : undef;
    # `@l = (9)` ITS LAST STATEMENT (a list assign to an array or hash field):
    # in the caller's context, the aggregate's list or the count assigned.
    my $laret = $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && $ret->inputs->[0]->operation eq 'Assign'
        && $ret->inputs->[0]->can('targets') && defined $ret->inputs->[0]->targets
        ? $ret->inputs->[0] : undef;
    my $listret = $ret->inputs->@* == 2 || $valueless || $hkv || $mret || $laret || $ctxlist;
    out("sub $name returns more than one reading") if $ret->inputs->@* > 2;
    # A METHOD OF THE CLASS FEATURE: $self is its first argument, its signature's
    # parameter i the i+1th (B::SoN's Parameter nodes). One reading @_ is not
    # T2's yet. Its arity is checked by its wrapper where it declares
    # parameters (`method m ()` is not checked).
    my %margs;
    my $is_method = blessed($sub) && ( $sub->isa('Chalk::MOP::Method') || $sub->isa('Chalk::MOP::Phaser') );   # ADJUST, a field's default: methods of no parameters
    # (A FIELD'S DEFAULT runs once for each object its constructor makes: a
    # {...} in it is made where it runs, each object its own)
    if ($is_method) {
        my @gn = $g->component;
        # (A DEFAULT THE BODY COMPUTES -- `($seen = {})` -- reads @_ only by
        # counting it, as a sub's: see $counted below)
        my ($args) = grep { $_->operation eq 'ArgsSource' } @gn;
        out("method $name reads \@_") if $args && !_only_counts_args(@gn);
        my $np = $sub->can('params') ? scalar +($sub->params // [])->@* : 0;
        out("method $name has a parameter past its declared ones")
            if grep { $_->operation eq 'Parameter' && ( $_->index // 0 ) >= $np } @gn;
        # A SLURPY PARAMETER (`method f ($x, @rest)`, its last): the method
        # takes @_ as one array (its invocant first), the slurpy one a copy of
        # what is past the others; its arity checked by its wrapper.
        my @pnames = map { ref($_) ? $_->{name} // $_->{sigil} // '' : $_ // '' } +($sub->can('params') ? $sub->params // [] : [])->@*;
        my ($sl) = grep { $pnames[$_] =~ /\A[@%]/ } 0 .. $#pnames;
        out("method $name has a slurpy parameter not its last") if defined $sl && $sl != $#pnames;
        out("method $name has a slurpy parameter B::SoN gives not as declared")
            if grep { $_->operation eq 'Parameter' && ( $_->can('sigil') ? $_->sigil // '$' : '$' ) ne '$' && !( defined $sl && ( $_->index // -1 ) == $sl ) } @gn;
        $margs{slurpy} = $sl;
        $margs{ refaddr($_) } = 0 for grep { $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' && ( $_->symbol // '' ) eq 'self' } @gn;
        $margs{ refaddr($_) } = $_->index + 1 for grep { $_->operation eq 'Parameter' && ( $_->can('sigil') ? $_->sigil // '$' : '$' ) eq '$' } @gn;
        $margs{np} = $np;
        $margs{counted} = $args;
        # AN OPTIONAL ONE (`method set ($k, $v, $as = 'Int')`): @_ as one
        # array too, its argument there or its default, one made the same
        # anywhere.
        $margs{optional} = ( $sub->can('signature') ? $sub->signature // {} : {} )->{optional} // 0;
        out("method $name has a default that is not made the same anywhere")
            if grep { $_->operation eq 'Parameter' && blessed( $_->inputs->[0] ) && !$_->inputs->[0]->all_made_the_same } @gn;
    }
    # A SUB MADE IN A METHOD READING ITS FIELDS (`method n { my $in = sub
    # ($k) { exists $m{$k} } ... }`): perl's closure over the method's pad, a
    # field among it. Called directly (B::SoN resolved it) only from the
    # method that makes it, it is handed that method's object as a last,
    # hidden argument (self_arg): its fields are that object's. As a code
    # value (one that may be called anywhere) it holds it (env_self).
    my $self_arg = !$is_method && _reads_a_field( $g, {} );
    my $env_self = $self_arg && $closure ? 1 : 0;   # (as a code value: from its cells, code_value)
    $self_arg = 0 if $env_self;
    out("sub $name reads a field and is no closure of a method") if $self_arg && $name !~ /::__ANON__/;
    use Chalk::Target::LLVM::Builder::Args ();
    my $an = Chalk::Target::LLVM::Builder::Args->new;
    my @reads = $is_method ? () : eval { $an->_collect_positional_arg_reads($g, $name) };
    # @_ READ AS A LIST (join(@_), "@_", scalar(@_), for (@_)): the sub takes
    # @_ as one %Array its caller builds -- the list convention. A write to
    # $_[N] (the caller's variable) or a signature is not T2's.
    # A CLOSURE takes @_ as one array always (its code value's calling
    # convention), its captured cells as its environment.
    my $list = !$is_method && !$@ && ( $an->read_as_a_list || $closure ) && !$an->written && !$an->slurpy && !$an->signature;
    # @_ WRITTEN, OR READ OTHER THAN BY ONE POSITIONAL STYLE (shifts and
    # $_[N] mixed, a pop, @_ handed to an op): the sub takes @_ as the array
    # of aliases its caller builds -- a store into it reaches the caller's
    # variable, a read sees it as it is now. (Not a signature's: its
    # parameters are its own.)
    # (One that SHIFTS @_ as well, its other reads where the graph orders
    # none -- `my %a = @_` after a shift -- is not: they would read it whole.)
    my $declared = grep { $_->operation eq 'Parameter' } $g->component;
    my $shifted = grep { $_->operation eq 'Call' && $_->mutates_array && blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq 'ArgsSource' } $g->component;
    $list ||= !$is_method && !$declared && !$shifted && ( $@ || $an->written );
    # (A REFERENCE TO AN ELEMENT OF @_ -- `\$_[0]` -- is to the caller's own
    # container: @_ taken as that array of aliases too.)
    $list ||= !$is_method && !$declared && !$shifted
        && grep { $_->operation eq 'Ref' && $_->element_subscript && !$_->is_alias_ref && blessed( $_->element_subscript->inputs->[0] ) && $_->element_subscript->inputs->[0]->operation eq 'ArgsSource' } $g->component;
    # A SUB SOME CALL PASSES A PLACE (B::SoN could not prove the alias
    # private: aliases-as-places): its @_ reads -- `$_[N]`, a shift, `my (...)
    # = @_` -- see the caller's variable as it is when they run, so it takes
    # @_ as the array of aliases its caller builds. (So does a foreach
    # iterator aliased by reference, B::SoN's read through the pass's element
    # reference: perl hands the element -- by value, a store to it before
    # `$_[0]` was lost, `1` for `5`: probe x/xm27. Not one of a foreach over
    # @_: its element may be a caller's literal, which an alias of it stops
    # at -- by value, as before.)
    $list ||= !$is_method && !$declared && grep {
        my $k = $_;
        $k->is_sub_call && grep { blessed($_) && ( _names_a_place($_) || _of_no_args( _element_ref_read($_) ) ) } $k->inputs->@*
        # (a method named at run time may be any sub that has a name: no sort
        # block, nor one T2 makes -- a regex, a BEGIN block -- of no class)
    } $b->calls_to($sub), $o{nameless} || !$sub->class ? () : $b->calls_to(undef);
    # A SUB A CALL PASSES A LIST (`f(@$r)`, `&f`): its count is the list's, known
    # at run time only -- @_ as that one array too.
    $list ||= !$is_method && !$declared && grep {
        my $k = $_;
        ( $k->dispatch_kind // '' ) eq 'direct' && grep { blessed($_) && !$_->is_memory_version && _is_list($_) } $k->inputs->@*
    } $b->calls_to($sub);
    # A SLURPY TAIL (`my ($c, @x) = @_`, `sub f ($c, @x)` -- perigrin: the same)
    # takes @_ as one array: the positional targets its elements 0..k-1, the
    # slurpy one a copy of the rest.
    my $slurpy = !$is_method && !$@ && !$closure && !$an->written && !$an->read_as_a_list ? $an->slurpy : undef;
    my @positional = $slurpy ? @reads : ();
    $list = 1 if $slurpy;
    # A SIGNATURE'S OPTIONAL PARAMETERS (`($a, $b = 3)`): @_ as one array,
    # each such parameter its argument where one was passed, else its default
    # -- one made the same anywhere (a constant), made at entry. Perl dies
    # with too many arguments: the count is checked at each call, so such a
    # sub is called directly only.
    # (B::SoN's `mandatory` counts every positional parameter, optional ones too)
    my $decl = !$is_method && $sub->can('signature') ? $sub->signature // {} : {};
    my @defaulted = grep { $_->operation eq 'Parameter' && blessed( $_->inputs->[0] ) } $g->component;
    # (AN ANON SUB'S SIGNATURE RECORD may be missing: its counts then from its
    # Parameters -- the defaulted ones trail, perl's rule. Audit 6, U1 ug06 --
    # and, for a default the body computes, the count it tests, `@_ > 1` for
    # the parameter 1.)
    my @tested = map { $_->inputs->[1]->value } grep { $_->operation eq 'NumGt' && $_->inputs->[0]->operation eq 'Count' && $_->inputs->[0]->presence_test } $g->component;
    if ( !$is_method && $an->signature && ( @defaulted || @tested ) && !defined $decl->{mandatory}
            && !grep { $_->operation eq 'Parameter' && ( $_->sigil // '$' ) ne '$' } $g->component ) {
        my $all = 0;   # (not sort: a sort block's $b is the builder here)
        $all < $_->index + 1 and $all = $_->index + 1 for grep { $_->operation eq 'Parameter' } $g->component;
        $all < $_ + 1 and $all = $_ + 1 for @tested;
        my $first = $all;
        $first > $_ and $first = $_ for @tested, map { $_->index } @defaulted;
        $decl = { mandatory => $all, optional => $all - $first };
    }
    # (A DEFAULT THE BODY COMPUTES -- `($x = g())`: B::SoN tests @_'s count
    # and calls g where none was passed -- reads @_ only by counting it.)
    my $counted = grep( { $_->operation eq 'ArgsSource' } $g->component ) && _only_counts_args( $g->component );
    my $optional = !$is_method && !$closure && !$@ && $an->signature && ( $decl->{optional} // 0 ) > 0
        && !$an->written && ( !$an->read_as_a_list || $counted );
    if ($optional) {
        out("sub $name has an optional parameter of no default") if @defaulted != $decl->{optional} && !$counted;
        out("sub $name has a default that is not made the same anywhere") if grep { !$_->inputs->[0]->all_made_the_same } @defaulted;
        @positional = grep { defined } @reads unless $slurpy;
        $list = 1;
    }
    # A SIGNATURE PARAMETER THE BODY NEVER READS (`sub g ($k, $x)` reading
    # only $k) has its place all the same: its argument passed, unused. (Its
    # arity is checked at each call: called directly only, as above.)
    my $padded;
    if (!$optional && !$is_method && !$closure && !$slurpy && !$@ && $an->signature && !( $decl->{optional} // 0 )
           && !$an->written && !$an->read_as_a_list && ( $decl->{mandatory} // 0 ) >= @reads) {
        $padded = ( $decl->{mandatory} // 0 ) > @reads || grep { !defined } @reads;
        @reads = map { $reads[$_] // Chalk::Target::LLVM::Builder::Unread->new } 0 .. $decl->{mandatory} - 1;
    }
    # A CLOSURE'S SIGNATURE (`sub ($n) {...}`, `sub ($id, @rest)`): its
    # parameters from @_, the one array its code value is called with; its
    # arity checked at its entry, at least and at most -- a run-time stop
    # where perl dies (a call through a code value has no count known here).
    my $sigclosure = $closure && !$@ && $an->signature && !$an->written && ( !$an->read_as_a_list || $counted );
    my ($cmin, $cmax);
    if ($sigclosure) {
        $slurpy = $an->slurpy;
        if (( $decl->{optional} // 0 ) > 0 || @defaulted) {
            out("closure $name has an optional parameter of no default") if $slurpy || defined $decl->{optional} && @defaulted != $decl->{optional} && !$counted;
            out("closure $name has a default that is not made the same anywhere") if grep { !$_->inputs->[0]->all_made_the_same } @defaulted;
        }
        @positional = grep { defined } @reads;
        # (an anon sub's signature record may be missing: its parameters
        # then, by place -- a trailing one never read is not there, and a
        # call passing it stops, loudly)
        my $all = $decl->{mandatory};
        unless (defined $all) {
            $all = 0;   # (not sort: a sort block's $b is the builder here)
            $all < $_->index + 1 and $all = $_->index + 1 for grep { $_->operation eq 'Parameter' && ( $_->sigil // '$' ) eq '$' } $g->component;
        }
        my $opt = defined $decl->{mandatory} ? $decl->{optional} // 0 : scalar @defaulted;
        $cmin = $slurpy ? scalar @positional - $opt : $all - $opt;
        $cmax = $slurpy ? undef : $all;
        # PERL DIES ON ANOTHER ARITY: a call of a code value that reaches this
        # closure with another count -- a list's or not -- is the entry's
        # check, a run-time stop where perl would die (which call reaches it
        # is not known here: a refusal by count refused programs that ran).
        $list = 1;
    }
    out("closure $name reads \@_ other than T2 takes it") if $closure && !$list;
    # A CAPTURE USED BUT BY A CELL READ OR WRITE: B::SoN spells `$t += 1` on
    # one as Coerce(CellParam) + 1, with no write -- lowered, $t never changed
    # (0 for 16). Refused.
    out("closure $name uses a capture other than by reading or writing it (an op-assign)")
        if grep { my $p = $_; grep { blessed($_) && $_->operation !~ /\A(?:CellRead|CellWrite|MakeCell|AnonSub)\z/ } ( $p->consumers // [] )->@* }
           grep { $_->operation eq 'CellParam' } $g->component;
    out("sub $name captures a variable (a named sub's closure)") if !$closure
        && grep { $_->operation eq 'CellParam' } $g->component;
    # $_[N] READ ANYWHERE is the Nth argument: the binder (Builder/Args.pm) keeps one
    # read per index, and a position never read is a hole it refuses. A sub
    # that reads @_ only so binds every such read -- after a store, twice --
    # to its argument; an unread position is a placeholder (its argument
    # passed, unused).
    my @also;
    if (!$is_method && !$list && !$@ && @reads && !$an->written && !$an->read_as_a_list
            && !$an->slurpy && !$an->signature
            && !grep { blessed($_) && !$_->is_arg_element } @reads) {
        my %by;
        push $by{ $_->inputs->[1]->value }->@*, $_ for grep { $_->is_arg_element } $g->component;
        my $max = -1;   # (not sort: a sort block's $b is the builder here)
        $max < $_ and $max = $_ for keys %by;
        @reads = map { $by{$_} ? $by{$_}[0] : Chalk::Target::LLVM::Builder::Unread->new } 0 .. $max;
        @also = map { my $i = $_; map { [ $_, $i ] } $by{$i}->@[ 1 .. $by{$i}->$#* ] } grep { $by{$_} } 0 .. $max;
    }
    out("sub $name reads \@_ other than by shifts, \$_[N] or a signature")
        if !$is_method && !$list && ( $@ || grep { !blessed($_) } @reads
        or $an->written || $an->read_as_a_list || $an->slurpy );
    @reads = () if $list;
    # A SIGNATURE'S OPTIONAL PARAMETER has a default the body computes: not
    # T2's yet (dropped, `($a, $b = 3)` gave $b undef). Its arity is checked
    # at each call (perl dies on another).
    my $sig = $is_method ? $margs{np} > 0 : $an->signature;
    if ($sig && !$is_method && !$optional && !$sigclosure) {
        # (a Parameter with a default is bound only where $optional is: else
        # dropped -- audit 6, U1 ug06)
        out("sub $name has an optional signature parameter")
            if $decl->{optional} || @defaulted || ( $decl->{mandatory} // scalar @reads ) != ( $slurpy ? @positional : @reads );
    }
    # (a runtime class's -- Runtime/Impl.ll -- named apart: the program may have
    # a class of its name, chalk's own Chalk::MOP::Class where chalk is compiled)
    my $id = ( $b->{library} ? 'i_' : '_' ) . $name;
    $id =~ s/\W+/_/g;
    # Two subs one name (a method call's bare name): the second numbered.
    $id .= '_' . scalar keys $b->{funcs}->%* if grep { $_->{name} eq "\@f$id" } values +($b->{funcs} // {})->%*;
    $list = 1 if $is_method && ( defined $margs{slurpy} || $margs{optional} );
    my $nargs = $is_method ? 1 + $margs{np} : $list ? 1 : scalar @reads;
    my $fn = $b->{funcs}{ refaddr($sub) } = { name => "\@f$id", wrapper => "\@w$id", nargs => $nargs,
        sub => $sub,   # (held: found by its address, which a freed one's successor may have)
        # (or hands it on: a call of `want: caller` reads it to pass it -- trl102)
        reads_want => ( ( grep { $_->operation eq 'Wantarray' || $_->operation eq 'Call' && ( ( $_->can('want') ? $_->want : undef ) // '' ) eq 'caller' } $g->component ) ? 1 : 0 ),
        signature => $sig, list => $list, listret => $listret, list_copy => ( $ctxlist ? 1 : 0 ), closure => $closure, blocks => [] , minargs => ( $optional ? ( $decl->{mandatory} // 0 ) - $decl->{optional} : $slurpy && $sig ? scalar @positional : undef ),
        maxargs => ( $optional && !$slurpy ? $decl->{mandatory} // 0 : undef ),
        direct_only => ( $optional || $padded || $self_arg ? 1 : 0 ), self_arg => ( $self_arg ? 1 : 0 ), env_self => $env_self, sig_min => $cmin, sig_max => $cmax,
        npos => scalar @positional, slurpy_sigil => ( $slurpy && $sig ? ( $slurpy->can('sigil') ? $slurpy->sigil // '@' : '@' ) : undef ) };
    # (a sub made reads wantarray: set_want takes a call's context from the wire)
    $b->{wantarray_seen} = 1 if grep { $_->operation eq 'Wantarray' } $g->component;
    # A SIGNATURE'S ARITY, checked by its wrapper (a method call's entry):
    # perl's die naming the sub where another count is passed.
    if (!$is_method && !$closure && $sig) {
        # (a slurpy array the body never reads is no parameter here: any more are taken)
        $fn->{arity} = $list ? [ $fn->{minargs} // scalar @positional, $fn->{maxargs} // -1 ] : [ $nargs, ( $decl->{slurpy} // '' ) eq '@' ? -1 : $nargs ];
        $fn->{pname} = $name;
        $b->{strs}{$name} //= scalar keys $b->{strs}->%*;
    }
    if ($is_method && ( $list || $sig )) {   # (how many scalars, past its invocant)
        my $all = $margs{slurpy} // $margs{np};
        $fn->{arity} = [ $all - ( $margs{optional} // 0 ), ( defined $margs{slurpy} ? -1 : $all ), 1 ];
        $fn->{pname} = $name;
        $b->{strs}{$name} //= scalar keys $b->{strs}->%*;
    }
    if ( $is_method && $sub->isa('Chalk::MOP::Method') ) {   # (its class and its name: its invocant's check)
        $fn->{method_of} = [ $name =~ /\A(.*)::(\w+)\z/s ];
        $b->{strs}{$_} //= scalar keys $b->{strs}->%* for $fn->{method_of}->@*;
        $fn->{takes_sig} = ( ( $sub->signature // {} )->{kind} // '' ) ne 'implicit';
    }
    my @argn = map { Chalk::Target::LLVM::Node::_n(op => 'Arg', type => '%Slot', attr => { index => $_ }) } 0 .. ( $is_method ? $nargs : scalar @reads ) - 1;
    $argn[$_]->set_name("%a$_") for 0 .. $#argn;
    my $argsarr = $list ? Chalk::Target::LLVM::Node::_n(op => 'Arg', type => '%Array*', attr => { index => 0 }) : undef;
    $argsarr->set_name('%a0') if $argsarr;
    local $b->{fn} = $fn;   # (what is known of the sub being built is its record's: a new one knows nothing)
    $fn->{sub} = $sub;
    $b->{fn}{in_field_default} = 1 if blessed($sub) && $sub->isa('Chalk::MOP::Phaser::FieldInit');
    $b->{fn}{argsarr} = $argsarr;
    # A READ OF `my (...) = @_` made where it is used reads @_ then: one the
    # sub shifts first would be of the shifted array.
    $b->{fn}{args_mutated} = $list && scalar grep { $_->operation eq 'Call' && $_->mutates_array
        && blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq 'ArgsSource' }
        $g->component;
    $b->{fn}{locs} = {};
    $b->{fn}{fresh_vars} = {};
    $b->{fn}{memo} = {};
    $b->{fn}{lvals} = {};       # (a variable of this name in another sub is another)
    $b->{fn}{args_vals} = {};
    $b->{fn}{args} = $is_method ? { map { ( $_ => $argn[ $margs{$_} ] ) } grep { /\A\d+\z/ } keys %margs }
                                  : { ( map { ( refaddr( $reads[$_] ) => $argn[$_] ) } 0 .. $#reads ), ( map { ( refaddr( $_->[0] ) => $argn[ $_->[1] ] ) } @also ) };
    $b->{fn}{self} = $is_method ? $argn[0] : undef;   # a field's object
    # (a closure of a method reading its fields: the object it is handed)
    if ($self_arg) { $b->{fn}{self} = Chalk::Target::LLVM::Node::_n(op => 'Arg', type => '%Slot', attr => { index => -1 }); $b->{fn}{self}->set_name('%self') }
    $b->{fn}{func_name} = $name;
    $b->{fn}{cells} = $closure ? $o{cells} : undef;
    $b->{fn}{env} = $closure ? do { my $e = Chalk::Target::LLVM::Node::_n(op => 'Arg', type => '%Slot**', attr => { index => 1 }); $e->set_name('%env'); $e } : undef;
    $b->{fn}{own_nodes} = [ $g->component ];
    $b->{fn}{eval_at} = eval_regions_at( $b->{fn}{own_nodes}->@* );
    $b->settle_types( map { $_->inputs->@* } grep { $_->operation eq 'Parameter' } $b->{fn}{own_nodes}->@* );   # (its defaults, made at entry: the rest once its return is known)
    $b->{fn}{evals} = [];
    $b->{fn}{eval_opened} = {};
    $b->{fn}{in_func} = 1;
    $b->{fn}{alias_open} = [];   # (the caller's $_ saves are the caller's: topic_put_back)
    # A FORMAT's sub (B::SoN's __FORMAT__:<handle>), which `write` calls.
    $b->{fn}{format_of} = $name =~ /__FORMAT__:(.+)\z/ ? $1 : undef;
    $b->{fn}{ret} = $ret;
    $b->find_unversioned($g->component);
    $b->{fn}{depth} = 0;
    my $start = $ret;
    for (1 .. 100_000) {
        last if $start->operation eq 'Start';
        $start = $start->can('control_in') && blessed($start->control_in) ? $start->control_in
               : $start->operation =~ /\A(?:Region|Proj|Exc)\z/ ? $start->inputs->[0]
               : out("no way back to Start in $name");
    }
    $b->new_block('entry');
    $b->{fn}{self} = $b->emit(op => 'Load', type => '%Slot', inputs => [ $b->emit(op => 'EnvGet', type => '%Slot*', inputs => [ $b->{fn}{env},
        $b->emit(op => 'Const', type => 'i64', attr => { value => $o{captures} }) ]) ]) if $env_self;
    # THE CALLER'S CONTEXT, read first (a call in the body sets it).
    my $want = $b->emit(op => 'GetWant', type => 'i1');
    my $void = $b->emit(op => 'GetVoid', type => 'i1');
    # (wantarray reads them: the context this call was made in)
    $b->{fn}{fn_ctx} = [ $want, $void ];
    if ($is_method && $list) {
        # A METHOD'S ARGUMENTS FROM @_ (one with a slurpy or an optional
        # parameter): its count, $self its first, each parameter its place's.
        # (Its wrapper gives perl's die for a count; a call straight to it has
        # passed no wrapper.)
        my ( $min, $max ) = map { $_ < 0 ? $_ : $_ + 1 } $fn->{arity}->@[ 0, 1 ];
        $b->emit(op => 'ArgsMin', type => 'void', inputs => [ $argsarr ], attr => { n => $min });
        $b->emit(op => 'ArgsMax', type => 'void', inputs => [ $argsarr ], attr => { n => $max }) if $max >= 0;
        $b->{fn}{self} = $b->emit(op => 'AGet', type => '%Slot', inputs => [ $argsarr, $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }) ]);
        # (@_ is the arguments past the invocant)
        $b->{fn}{memo}{ refaddr( $margs{counted} ) } = $b->{fn}{argsarr} = $b->args_rest( $argsarr, 1, '@' ) if $margs{counted};
        my %is = map { ( refaddr($_) => $_ ) } $g->component;
        $b->{fn}{args}{$_} = $b->{fn}{self} for grep { $is{$_} && $is{$_}->operation eq 'LexicalAccess' } keys %margs;
        my @params;   # (in their order: a hash's differs from run to run)
        push $params[ $_->index ]->@*, $_ for grep { $_->operation eq 'Parameter' } $g->component;
        for my $p (map { ( $_ // [] )->@* } @params) {
            my $sg = $p->sigil // '$';
            $b->emit(op => 'ArgsPairs', type => 'void', inputs => [ $argsarr ], attr => { n => $p->index + 1 }) if $sg eq '%';
            my $v = $b->param_value( $argsarr, $p, $p->index + 1 );
            if ( $sg eq '$' ) { $b->{fn}{args}{ refaddr($p) } = $v } else { $b->{fn}{memo}{ refaddr($p) } = $v }
        }
    }
    # A METHOD'S $self READ AS A PLACE (a closure captures it, a call is handed
    # it) lives in a cell (pad_slot): the invocant, stored there at entry
    # (B::SoN's methstart writes no Assign).
    if ($is_method) {
        my ($s) = grep { $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' && ( $_->symbol // '' ) eq 'self' && $_->is_location } $g->component;
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->{fn}{self}, $b->location($s) ]) if $s;
    }
    if ($slurpy || $optional || $sigclosure) {
        # A SIGNATURE'S ARITY: at least its positional parameters (perl dies
        # with fewer -- a run-time stop here, as a signature's wrapper's is).
        # (a closure's: perl's die, at the call's site -- code_call's)
        my $anon = $sigclosure && $sig ? _anon_name($b, $name) : undef;
        if (defined $anon) {
            $b->emit(op => 'ArgsArity', type => 'i1', inputs => [ $argsarr, $b->const_str($anon) ], attr => { min => $cmin, max => $cmax // -1 });
            $b->after_call;
        }
        else {
            $b->emit(op => 'ArgsMin', type => 'void', inputs => [ $argsarr ], attr => { n => $cmin // $fn->{minargs} // scalar @positional }) if $sig;
            $b->emit(op => 'ArgsMax', type => 'void', inputs => [ $argsarr ], attr => { n => $cmax }) if $sig && defined $cmax;
        }
        $b->emit(op => 'ArgsPairs', type => 'void', inputs => [ $argsarr ], attr => { n => scalar @positional })
            if $sig && $slurpy && ( $slurpy->can('sigil') ? $slurpy->sigil // '' : '' ) eq '%';
        # ITS PARAMETERS, made here: each its argument, the slurpy one the rest.
        for my $p (grep { $_->operation eq 'Parameter' } $g->component) {
            $b->{fn}{memo}{ refaddr($p) } = $b->param_value( $argsarr, $p, $p->index );
        }
    }
    # `return g()` IS CALLED IN THE CALLER'S CONTEXT: it is handed on.
    # (Not one B::SoN says perl called in scalar context -- `my $v = e0()`,
    # `scalar(e0())` as the last statement: its one value. Audit 8, R14.)
    my $tail = $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && $ret->inputs->[0]->operation eq 'Call'
        && !_scalar_call( $ret->inputs->[0] )
        && !Chalk::Native::signature( $ret->inputs->[0]->name )   # (a C function's one value: none to hand on)
        && ( ( $ret->inputs->[0]->dispatch_kind // '' ) eq 'direct'
             # (a method's or a code value's in the caller's context: B::SoN
             # gives it no want. One folded from `my $c = $o->m; return $c`
             # has want=scalar: called so, its scalar returned)
             || ( $ret->inputs->[0]->dispatch_kind // '' ) =~ /\A(?:method|dynamic_method|indirect)\z/
                && ( ( $ret->inputs->[0]->can('want') ? $ret->inputs->[0]->want : undef ) // 'caller' ) eq 'caller' )
        ? $ret->inputs->[0] : undef;
    # A MERGE RETURNED, ONE WAY A CALL (`if ($x) { return g() } return 7`),
    # B::SoN's stamp a List: each way in the caller's context -- the call's
    # handed on, another's a list of it or it -- and the merge their list's
    # reference or scalar. (Stamped other, a merge of scalars: its value.)
    # (In a sub's list-context copy -- ctxlist -- the same, its caller's
    # context a list.)
    my $rphi = ( !$listret || $ctxlist && refaddr($ctxlist) == refaddr( $ret->inputs->[0] ) ) && !$tail && $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && $ret->inputs->[0]->operation eq 'Phi'
        && $ret->inputs->[0]->stamp_is(qw(List Array))   # static type
        && !$ret->inputs->[0]->memory && blessed( $ret->inputs->[0]->region ) && $ret->inputs->[0]->region->operation eq 'Region'
        && ( grep { blessed($_) && $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'direct' } $ret->inputs->[0]->inputs->@* )
        ? $ret->inputs->[0] : undef;
    # (OR A WAY MADE IN THE CALLER'S CONTEXT among its ways, whatever its stamp: _caller_way)
    $rphi //= !$tail && $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] ) && $ret->inputs->[0]->operation eq 'Phi'
        && !$ret->inputs->[0]->memory && blessed( $ret->inputs->[0]->region ) && $ret->inputs->[0]->region->operation eq 'Region'
        && ( grep { defined _caller_way($_) || _needs_context($_) } $ret->inputs->[0]->inputs->@* ) ? $ret->inputs->[0] : undef;
    # (OR THE TWO READINGS OF ONE MERGE, `return if ...; /(a)(b)/`: B::SoN's
    # Return of the list's merge and the scalar's, a way of both made in the
    # caller's context. Each way is made once, in that context; one whose two
    # readings are two values, `(4, 5)` and its last, is of both -- ret_way.)
    my ( %two, %unread );
    if ( !$rphi && $ret->inputs->@* == 2 && 2 == grep { blessed($_) && $_->operation eq 'Phi' && !$_->memory && blessed( $_->region ) && $_->region->operation eq 'Region' } $ret->inputs->@* ) {
        my ( $lp, $sp ) = $ret->inputs->@*;
        # (a way both readings share, `$c ? ($x) : ()` merged: its scalar is not on the wire)
        if ( refaddr( $lp->region ) == refaddr( $sp->region ) && ( _share_a_way( $lp, $sp ) || grep { _needs_context( _listed_choice($_) // $_ ) } $lp->inputs->@* ) ) {
            out('a merge returned that something else reads') if grep { blessed($_) && refaddr($_) != refaddr($ret) } map { ( $_->consumers // [] )->@* } $lp, $sp;
            $rphi = $lp;
            my @ways = map { [ $lp->inputs->[$_], $sp->inputs->[$_] ] } 0 .. $lp->inputs->$#*;
            my @within;
            $unread{ refaddr($sp) } = 1;
            while ( my $way = shift @ways ) {
                my ( $l, $s ) = $way->@*;
                next if blessed($l) && blessed($s) && refaddr($l) == refaddr($s);
                # (a merge within, of both readings: its ways are paired as these are)
                if ( blessed($l) && blessed($s) && $l->operation eq 'Phi' && $s->operation eq 'Phi' && blessed( $l->region ) && blessed( $s->region )
                     && refaddr( $l->region ) == refaddr( $s->region ) && ( _caller_way($l) // '' ) eq 'merge' ) {
                    $unread{ refaddr($s) } = 1;
                    push @within, $l, $s;
                    push @ways, map { [ $l->inputs->[$_], $s->inputs->[$_] ] } 0 .. $l->inputs->$#*;
                    next;
                }
                # (a choice returned as a list of it, `return $x ? (4, 5) : ()`:
                # its scalar the choice's own)
                my $pick = _listed_choice($l);
                my $s0 = $s;
                $s0 = $s0->inputs->[0] while blessed($s0) && $s0->operation eq 'Coerce';
                if ( $pick && blessed($s0) && refaddr($pick) == refaddr($s0) ) { $two{ refaddr($l) } = { way => $pick }; next }
                out('a merge returned whose way has two readings T2 cannot pair')
                    if !blessed($l) || !blessed($s) || _needs_context($l) || _needs_context($s)
                    || $pick || $two{ refaddr($l) } && refaddr( $two{ refaddr($l) }{scalar} ) != refaddr($s);
                $two{ refaddr($l) } = { scalar => $s };
            }
            my %ours = map { ( refaddr($_) => 1 ) } $lp, $sp, @within;
            out('a merge within one returned, that something else reads') if grep { blessed($_) && !$ours{ refaddr($_) } } map { ( $_->consumers // [] )->@* } @within;
        }
    }
    $b->{fn}{ret_two} = \%two;
    $b->{fn}{unread_phi} = \%unread;   # (its ways are the list's, made there)
    # A SUB'S ONE VALUE MADE IN ITS CALLER'S CONTEXT (`sub w { caller() }`, `return @a`): the same, one way.
    my $ctxone = !$tail && !$rphi && $ret->inputs->@* == 1 && ( _caller_way( $ret->inputs->[0] ) // '' ) =~ /\A(?:builtin|slice|items|empty|whole)\z/
        ? $ret->inputs->[0] : undef;
    # A CHOICE OF SUCH A WAY AND ANOTHER (`if ($x) { }` its last statement:
    # B::SoN's And of $x and `()`): each made so, the one chosen returned.
    my $ctxpick = !$tail && !$rphi && !$ctxone && $ret->inputs->@* == 1 && blessed( $ret->inputs->[0] )
        && $ret->inputs->[0]->operation =~ /\A(?:And|Or|DefinedOr|TernaryExpr)\z/
        && ( grep { defined _caller_way($_) } $ret->inputs->[0]->inputs->@* ) ? $ret->inputs->[0] : undef;
    if ($rphi) {
        # (a merge of scalars within -- `return 1 if ...; return 0` beside a
        # `return g()`, Test::Chalk's isa_ok -- is one value: ret_way makes it so.
        # A variable that a loop wrote is one too, and its merge is among its own ways)
        my $scalars; $scalars = sub ($p, $seen) {
            return 1 if $seen->{ refaddr($p) }++;
            return 0 if $p->memory || !blessed( $p->region ) || $p->region->operation !~ /\A(?:Region|Loop)\z/;
            return !grep { !blessed($_) || _is_list($_) || $_->operation eq 'Phi' && !$scalars->($_, $seen) } $p->inputs->@*;
        };
        for my $w ($rphi->inputs->@*) {
            next if blessed($w) && $w->operation eq 'Call' && ( $w->dispatch_kind // '' ) eq 'direct';
            next if defined _caller_way($w) || _needs_context($w) || blessed($w) && $two{ refaddr($w) };
            next if blessed($w) && $w->operation eq 'Phi' && $scalars->($w, {});
            out('a merge returned whose way is a list or a merge') if !blessed($w) || _is_list($w) || $w->operation eq 'Phi';
        }
    }
    # (known before its walk: a call of itself in it. A call returned, of a sub
    # that calls this one: taken to be, a tail call's end below says)
    $fn->{listret} = 1 if $rphi || $ctxone || $ctxpick || $tail;
    local $fn->{open} = 1;
    $b->{fn}{ret_phi} = $rphi ? { refaddr($rphi) => $want } : undef;
    my @nested;
    if ($rphi) {   # (and each merge within it that has such a way: its ways made so)
        my @q = $rphi->inputs->@*;
        while ( defined( my $w = shift @q ) ) {
            next unless ( _caller_way($w) // '' ) eq 'merge' && !$b->{fn}{ret_phi}{ refaddr($w) };
            $b->{fn}{ret_phi}{ refaddr($w) } = $want;
            push @nested, $w;
            push @q, $w->inputs->@*;
        }
    }
    $b->settle_types( $b->{fn}{own_nodes}->@* );
    $b->schedule;
    $b->{fn}{ret_fn} = $fn;
    # (A CALL THAT IS THE SCALAR READING of a returned list, `(@x, w())`: the
    # list's last item, made in this sub's caller's context -- set_want)
    $b->{fn}{scalar_face} = do {
        my $s = $ret->inputs->@* == 2 ? $ret->inputs->[1] : undef;
        $s = $s->inputs->[0] while blessed($s) && $s->operation eq 'Coerce';
        blessed($s) && $s->operation eq 'Call' ? refaddr($s) : undef;
    };
    $b->{fn}{tail} = $tail ? { call => refaddr($tail), want => $want, void => $void }
                     : $rphi ? { calls => { map { ( refaddr($_) => 1 ) } grep { blessed($_) && $_->operation eq 'Call' && !_scalar_call($_) } map { _choices( _listed_choice($_) // $_ ) } map { $_->inputs->@* } $rphi, @nested }, want => $want, void => $void }
                     : undef;
    $b->{fn}{jumps} = {};   # this function's early exits
    $b->{fn}{rethrows_taken} = {};
    $b->{fn}{checked_derefs} = {};   # the dereferences made with perl's die (whole_deref, whole_hash)
    $b->walk($start);
    # (a way out B::SoN gave that T2 never took would skip its restores. Not one
    # of what T2 has no die for: a field given its value, and an element read
    # or asked for through what is no reference, which stops the program -- unless tied;
    # nor a list assign to variables of what stands on its own, each with its own way out: a
    # copy's dereference has one where it is copied; nor a dereference made
    # without perl's die, which stops the program on what is no reference)
    my $plain = sub ($n) {
        return 0 if $b->ties;
        return !$b->{fn}{checked_derefs}{ refaddr($n) } if $n->operation eq 'PostfixDeref';
        return 0 if $n->operation ne 'Assign' || !defined $n->targets;
        return !grep { blessed($_) && $_->operation !~ /\A(?:LexicalAccess|Constant|Parameter)\z/ && !$_->is_pinned
                && !( $_->operation eq 'PostfixDeref' && $_->copy ) } $n->inputs->@*;
    };
    my $no_die = $b->ties ? qr/\AFieldInit\z/ : qr/\A(?:FieldInit|Subscript|Exists)\z/;
    out('a rethrow edge T2 never takes (a ' . $_->inputs->[0]->operation . ')')
        for grep { $b->{has_eval} && !$b->{fn}{rethrows_taken}{ refaddr($_) } }
            grep { $_->operation eq 'Exc' && $_->inputs->[0]->operation !~ $no_die && !$plain->( $_->inputs->[0] ) && grep { blessed($_) && $_->operation eq 'Unwind' && $_->rethrow } ( $_->consumers // [] )->@* } $g->component;
    out('an early exit to a merge never reached') if $b->{fn}{jumps}->%*;
    out('an eval left open at the end') if $b->{fn}{evals}->@*;
    my $v = $ret->inputs->[0];
    # ENDED BY AN exit OR A die, NOTHING AFTER IT: the walk ends in a dead
    # block, the Return is never reached, and what B::SoN gives as the sub's
    # value is no value (BAIL_OUT's `exit 255` as its last statement).
    if ($b->{fn}{cur}{dead}) {
        $b->{fn}{cur}{term} = ['unreachable'];
        return $fn;
    }
    my $r;
    if ($ctxone) { $r = $b->ctx_way($want, $ctxone) }
    elsif ($ctxpick) {
        $r = $b->ret_pick( $want, $ctxpick, $name );
    }
    elsif ($rphi) {
        # (each way made in the caller's context at its end: ret_way)
        $fn->{listret} = 1;
        $r = $b->as($b->value($rphi), '%Slot');
    }
    elsif ($hkv) {
        my $h = $b->hash_of( $hkv->inputs->[0] );
        my $l = $b->emit(op => $hkv->lists_a_hash eq 'keys' ? 'HKeys' : 'HValues', type => '%Array*', inputs => [$h]);
        my $n = $b->as($b->emit(op => 'HCount', type => 'i64', inputs => [$h]), '%Slot');
        $r = $b->emit(op => 'Select', type => '%Slot', inputs => [ $want, $b->emit(op => 'ARef', type => '%Slot', inputs => [$l]), $n ]);
    }
    elsif ($valueless) {   # no element in a list, undef in a scalar
        my $l = $b->emit(op => 'ARef', type => '%Slot', inputs => [ $b->emit(op => 'NewArray', type => '%Array*') ]);
        $r = $b->emit(op => 'Select', type => '%Slot', inputs => [ $want, $l, $b->emit(op => 'Undef', type => '%Slot') ]);
    }
    elsif ($listret) {
        $b->void_return( $void, $ret );
        # A FRESH ARRAY of it: a constant one is made once, at entry, and the
        # caller may write the list it is handed (`for (f()) { $_ = 0 }`).
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        out("sub $name returns a /g match") if $mret && ( $mret->flags // '' ) =~ /g/;
        my $la = $laret ? $b->list_assigned($laret) : undef;
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $mret ? $b->array_of($mret) : $la ? $la->[1] : $b->as_list($v) ]);
        my $l = $b->emit(op => 'ARef', type => '%Slot', inputs => [$copy]);
        # (a list-context copy has no scalar reading: no call takes one)
        # (A ?: OF LISTS as the scalar reading is the chosen arm's last item,
        # the comma's, or undef for `()` -- value() read it as the arm's count,
        # zmi42. Made here where that item is one value: what runs is on the
        # chain, so none runs twice. Any other: refused, as for one value.)
        my $s1 = $ret->inputs->[1];
        $s1 = $s1->inputs->[0] while blessed($s1) && $s1->operation eq 'Coerce';
        my $tsv;
        if ( !$mret && !$la && blessed($s1) && $s1->operation eq 'TernaryExpr'
            && grep { blessed($_) && _is_list($_) } $s1->inputs->@[1, 2] ) {
            my ( $c, @arm ) = $s1->inputs->@*;
            my $one = sub ($i) { blessed($i) && !_is_list($i) && !defined _caller_way($i) };
            my $last = sub ($a) {
                return $a if $one->($a);
                my $list = blessed($a) && $a->operation eq 'ArrayLiteral' && !defined $a->symbol;
                my @it = $list ? grep { blessed($_) } $a->inputs->@* : ();
                out("sub $name returns a choice of a list and a value, as one value") if !$list || @it && !$one->( $it[-1] );
                return $it[-1];
            };
            my @last = ( $last->( $arm[0] ), $last->( $arm[1] ) );
            $tsv = $b->pick( $b->truth( $b->value($c) ), $c, sub ($i) { $last[$i] ? $b->as( $b->value( $last[$i] ), '%Slot' ) : $b->emit(op => 'Undef', type => '%Slot') } );
        }
        my $sv = $tsv ? $tsv
               : $mret ? $b->as( $b->match_truth($mret), '%Slot' )
               : $la ? $b->as( $la->[0], '%Slot' )

               : blessed( $ret->inputs->[1] ) ? $b->as($b->value( $ret->inputs->[1] ), '%Slot') : $b->emit(op => 'Undef', type => '%Slot');
        $r = $b->emit(op => 'Select', type => '%Slot', inputs => [ $want, $l, $sv ]);
    }
    elsif ($tail && ( $tail->dispatch_kind // '' ) ne 'direct') {
        # A TAIL CALL OF A METHOD OR A CODE VALUE: its wrapper gives, by the
        # context handed on, a list's reference or its scalar -- as a sub
        # returning a list does (`return $self->all`: a list of one for
        # perl's three, before).
        $fn->{listret} = 1;
        $r = $b->as($b->value($tail), '%Slot');
    }
    elsif ($tail && ( $b->is_glob_call($tail) || ( $tail->name // '' ) =~ /__(?:ANON|EVAL)__/ && !$b->plain_anon($tail) )) {
        # A TAIL CALL OF A SUB A GLOB IS GIVEN AT RUN TIME (glob_call), or of
        # a closure with captures (call's code_call): its wrapper's, by the
        # context handed on, as a method's.
        $fn->{listret} = 1;
        $r = $b->as($b->value($tail), '%Slot');
    }
    elsif ($tail) {
        # A TAIL CALL OF A SUB RETURNING A LIST: its result as it is (the
        # list's reference or its scalar, by the context handed on).
        my $t = $tail->target;
        my $cf = blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
        out('a tail call of a sub not made yet (recursion)') unless $cf && refaddr($cf) != refaddr($fn);
        $fn->{listret} = $cf->{listret} || $fn->{called_open};
        $r = $fn->{listret} ? $b->ret_way( $want, $tail ) : $b->as($b->value($tail), '%Slot');
    }
    else {
        out("sub $name returns a list as one value") if blessed($v) && _is_list($v);
        # (a choice whose arm is a list -- `$x ? ($x) : ()`, B::SoN stamps
        # it Unknown -- is no item or one in a list, undef or one in a
        # scalar: not one value either way -- fifth final audit, Q16)
        out("sub $name returns a choice of a list and a value, as one value")
            if blessed($v) && $v->operation eq 'TernaryExpr' && grep { blessed($_) && _is_list($_) } $v->inputs->@[1, 2];
        $r = blessed($v) ? $b->as($b->value($v), '%Slot') : $b->emit(op => 'Undef', type => '%Slot');
    }
    $b->{fn}{cur}{term} = [ 'retval', $r ];
    return $fn;
}


# void_return($void, $Return): where the caller wants nothing, a list of values
# is not given: its own variables' go as their scopes ended, then what the
# statement made, the last first, as perl's do. Asked only where a DESTROY can tell.
# shortcut: an array, a hash or a choice among them goes in T2's order; upgrade when a program shows it.
sub void_return ($b, $void, $ret) {
    my $l = $ret->inputs->[0];
    return unless $b->destroys && blessed($l) && $l->operation eq 'ArrayLiteral' && !defined $l->symbol;
    my @item = $l->inputs->@*;
    my $call = sub ($i) { $i->operation eq 'Call' && $i->is_sub_call };
    return if grep { !blessed($_) || !$call->($_) && ( _is_list($_) || defined _caller_way($_) || _is_choice($_) ) } @item;
    my ( @left, %own );
    for ( my $c = $ret->control_in; blessed($c) && $c->operation eq 'ScopeDrop'; $c = $c->control_in ) {
        my ($v) = grep { blessed($_) } $c->inputs->@*;
        next unless $v && grep { refaddr($_) == refaddr($v) } @item;
        unshift @left, $v unless $own{ refaddr($v) }++;
    }
    push @left, grep { !$own{ refaddr($_) } } reverse @item;
    # (the last item's call was given this sub's context: where that is void its value is no list)
    my @v = map { _is_list($_) && !_of_both_faces($_) ? $b->array_of($_) : $b->as( $b->value($_), '%Slot' ) } @left;
    my $from = $b->{fn}{cur};
    my ( $none, $given ) = ( $b->new_block('void_ret'), $b->new_block('ret') );
    $from->{term} = [ 'condbr', $void, $none, $given ];
    $b->{fn}{cur} = $none;
    $b->emit(op => 'ScopeEnd', type => 'void', inputs => [$_]) for @v;
    $none->{term} = [ 'retval', $b->emit(op => 'Undef', type => '%Slot') ];
    $b->{fn}{cur} = $given;
    return;
}

# _scalar_call($Call) -> perl called it in scalar context (B::SoN's want):
# one value, whatever its sub returns.
sub _scalar_call ($c) { return ( ( $c->can('want') ? $c->want : undef ) // '' ) eq 'scalar' ? 1 : 0 }

# ret_way($want, $way) -> one way into a merge a sub returns (ret_phi), in
# the caller's context $want: a call handed it on gives its list's
# reference or its scalar (a sub of one value: a list of it, or it); another
# value a list of it, or it.
# _caller_way($way) -> the kind of a way into a sub's value B::SoN made in
# the caller's context (producer docs/research/2026-12-05-list-assign-
# targets-and-the-caller-s-context.md, part 2): `()`, a match, a builtin of
# `want: caller`, a call of another kind handing that context on. undef else.
sub _caller_way ($w, $seen = undef) {
    return undef unless blessed($w);
    my $op = $w->operation;
    # (an eval's value in a sub's list-context copy: its list, or the empty one where it died)
    return 'evallist' if $op eq 'Phi' && ( Chalk::Target::LLVM::Builder::_eval_want_of($w) // '' ) eq 'list';
    # (a merge of ways, one of them such: each made so where it comes in)
    if ( $op eq 'Phi' && !$w->memory && blessed( $w->region ) && $w->region->operation eq 'Region' ) {
        $seen //= {};
        return undef if $seen->{ refaddr($w) }++;
        # (or a choice one arm of which is such, `$x ? (keys %h)[0] : 1`)
        return ( grep { defined _caller_way($_, $seen) || _is_choice($_) && _needs_context($_) } $w->inputs->@* ) ? 'merge' : undef;
    }
    # (`()`, or a list written out, `(1, 2)`: its items, or its last item's
    # scalar -- the comma's. A `[...]` is one value, a reference.)
    if ( $op eq 'ArrayLiteral' && !defined $w->symbol && _is_list($w) ) {
        return ( grep { blessed($_) } $w->inputs->@* ) ? 'items' : 'empty';
    }
    return 'whole' if defined _whole($w);
    return 'match' if $op =~ /\A(?:RegexMatch|Match)\z/ && _is_list($w);
    # (a list assign: its targets, or the count assigned)
    return 'assign' if $op eq 'Assign' && $w->can('targets') && defined $w->targets;
    # (a slice: its elements, or its last element's scalar)
    return 'slice' if $op eq 'Slice';
    # (keys, values or a sort an arm of a choice gives: no context of its own on the wire)
    return 'builtin' if $op eq 'Call' && ( $w->lists_a_hash || ( $w->builtin_kind // '' ) eq 'sorted' && !$w->stamp_is('Array') ) && !defined( $w->can('want') ? $w->want : undef );   # static type (Array: of a list, whoever calls)
    return 'call' if $SCALAR_COPY && $op eq 'Call' && $w->is_sub_call && _scalar_call($w);
    return undef unless $op eq 'Call' && ( ( $w->can('want') ? $w->want : undef ) // '' ) eq 'caller';
    return ( $w->dispatch_kind // '' ) eq 'builtin' ? 'builtin' : 'call';
}

# _share_a_way($list, $scalar) -> true where the two readings of a merge
# returned have one node, made in the caller's context, for the same way in
# (or two merges at one region that do: a return nested in returns).
sub _share_a_way ($l, $s) {
    return 0 unless blessed($l) && blessed($s);
    return defined _caller_way($l) ? 1 : 0 if refaddr($l) == refaddr($s);
    return 0 unless $l->operation eq 'Phi' && $s->operation eq 'Phi' && blessed( $l->region ) && blessed( $s->region )
        && $l->region->operation eq 'Region' && refaddr( $l->region ) == refaddr( $s->region );
    return scalar grep { _share_a_way( $l->inputs->[$_], $s->inputs->[$_] ) } 0 .. $l->inputs->$#*;
}

# ctx_way($want, $way) -> a way _caller_way names, made in the caller's
# context $want: its list's reference, or its scalar. (Both readings are
# made where they cost nothing more -- one read of the hash, of the stack,
# of the clock; a builtin with a reading T2 does not know is refused.)
sub ctx_way ($b, $want, $w) {
    my $kind = _caller_way($w) // return undef;
    my $sel = sub ($l, $s) {
        $b->emit(op => 'Select', type => '%Slot', inputs => [ $want, $b->emit(op => 'ARef', type => '%Slot', inputs => [$l]), $b->as($s, '%Slot') ]);
    };
    return $sel->( $b->emit(op => 'NewArray', type => '%Array*'), $b->emit(op => 'Undef', type => '%Slot') ) if $kind eq 'empty';
    if ($kind eq 'items') {
        my @it = grep { blessed($_) } $w->inputs->@*;
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->array_of($w) ]);
        # (an array or hash field's default: only its list is asked for)
        return $b->emit(op => 'ARef', type => '%Slot', inputs => [$copy]) if $b->{fn}{in_field_default};
        out('a list written out whose last item is a list, in its caller\'s context') if _is_list( $it[-1] );
        return $sel->( $copy, $b->value( $it[-1] ) );
    }
    if ($kind eq 'whole') {   # (its elements, or its count)
        if ( _whole($w) eq '%' ) {
            my $h = $b->hash_of($w);
            return $sel->( $b->emit(op => 'HPairs', type => '%Array*', inputs => [$h]), $b->emit(op => 'HCount', type => 'i64', inputs => [$h]) );
        }
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->array_of($w) ]);
        return $sel->( $copy, $b->emit(op => 'ALen', type => 'i64', inputs => [$copy]) );
    }
    if ($kind eq 'evallist') {
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->array_of($w) ]);
        return $b->emit(op => 'ARef', type => '%Slot', inputs => [$copy]);
    }
    if ($kind eq 'assign') {
        my ( $n, $now ) = $b->list_assigned($w)->@*;
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $now ]);
        return $sel->( $copy, $n );
    }
    # (a merge within: its own ways were made so, ret_phi)
    return $b->as( $b->value($w), '%Slot' ) if $kind eq 'merge';
    if ($kind eq 'slice') {
        # (its last element: index -1 of the copy, undef where it is empty)
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->array_of($w) ]);
        return $sel->( $copy, $b->emit(op => 'AGet', type => '%Slot', inputs => [ $copy, $b->emit(op => 'Const', type => 'i64', attr => { value => -1 }) ]) );
    }
    if ($kind eq 'match') {
        out('a /g match in its caller\'s context') if ( $w->flags // '' ) =~ /g/;
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->array_of($w) ]);
        return $sel->( $copy, $b->match_truth($w) );
    }
    # (a sub's, a method's, a code value's: handed this context, it gives its
    # list's reference or its scalar -- set_want, by $b->{fn}{tail}. A sub T2
    # made giving one value, `sub g { 5 }`, gives that in either: a list of it
    # or it, as ret_way makes one)
    if ($kind eq 'call') {
        my $r = $b->as( $b->value($w), '%Slot' );
        my $t = ( $w->dispatch_kind // '' ) eq 'direct' ? $w->target : undef;
        my $cf = blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
        return $r unless $cf && !$cf->{listret} && !_scalar_call($w);
        my $l = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'APush', type => 'void', inputs => [ $l, $r ]);
        return $sel->( $l, $r );
    }
    my @in = grep { blessed($_) } $w->inputs->@*;
    if ( $w->lists_a_hash ) {
        my $h = $b->hash_of( $in[0] );
        return $sel->( $b->emit(op => $w->lists_a_hash eq 'keys' ? 'HKeys' : 'HValues', type => '%Array*', inputs => [$h]),
            $b->emit(op => 'HCount', type => 'i64', inputs => [$h]) );
    }
    # (perl's sort in scalar context sorts nothing and gives undef; one whose
    # comparator is the program's would run it here, for a caller perl does not)
    if ( ( $w->builtin_kind // '' ) eq 'sorted' && $w->sort_cmp ) {
        local $b->{fn}{sort_listed} = refaddr($w);
        return $sel->( $b->hash_value( $w, 'Call' ), $b->emit(op => 'Undef', type => '%Slot') );
    }
    if ( $w->reads_call_stack ) {
        my $depth = @in ? $b->as( $b->value( $in[0] ), 'i64' ) : $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
        out('a caller(N) in its caller\'s context') if @in;
        return $sel->( $b->emit(op => 'Caller', type => '%Array*', inputs => [$depth]), $b->emit(op => 'CallerPkg', type => '%Slot', inputs => [$depth]) );
    }
    if ( $w->gives_local_time ) {
        out('a localtime of more than one argument') if @in > 1;
        my $t = @in ? $b->as( $b->value( $in[0] ), 'i64' ) : $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
        my $now = $b->emit(op => 'Const', type => 'i1', attr => { value => @in ? 0 : 1 });
        return $sel->( $b->emit(op => 'LocalTime', type => '%Array*', inputs => [ $t, $now ]), $b->emit(op => 'LocalTime', type => '%Str', inputs => [ $t, $now ]) );
    }
    out( 'a ' . ( $w->name // 'builtin' ) . ' in its caller\'s context' );
}

# _choices($n) -> what a choice (&&, ||, //, ?:) of ways may give: its arms, and theirs.
sub _choices ($n) {
    return () unless blessed($n);
    return $n unless $n->operation =~ /\A(?:And|Or|DefinedOr|TernaryExpr)\z/;
    return map { _choices($_) } $n->operation eq 'TernaryExpr' ? $n->inputs->@[1, 2] : $n->inputs->@*;
}

# _is_choice($n) -> it is one of &&, ||, //, ?:.
sub _is_choice ($n) { my @may = _choices($n); return @may > 1 }

# _needs_context($way) -> a value whose list and scalar are not one value (a
# match, keys, a slice, a call handed the context), or a choice or a merge of one.
sub _needs_context ($w, $seen = {}) {
    return 0 if !blessed($w) || $seen->{ refaddr($w) }++;
    if ( ( _caller_way($w) // '' ) eq 'merge' ) { return ( grep { _needs_context($_, $seen) } $w->inputs->@* ) ? 1 : 0 }
    my @may = _choices($w);
    return ( grep { ( _caller_way($_) // '' ) =~ /\A(?:match|slice|builtin|call|assign)\z/ || @may > 1 && _is_list($_) } @may ) ? 1 : 0;
}

# _listed_choice($way) -> the choice a list written out holds alone (B::SoN's
# list reading of `return wantarray ? (4, 5) : "s"`), or undef.
sub _listed_choice ($w) {
    return undef unless blessed($w) && $w->operation eq 'ArrayLiteral' && !defined $w->symbol && _is_list($w);
    my @it = grep { blessed($_) } $w->inputs->@*;
    return @it == 1 && _is_choice( $it[0] ) ? $it[0] : undef;
}

# _whole($n) -> the sigil of an array or a hash read whole (a `my` one, a
# package's, a field's, a dereferenced one), or undef: its elements in a list,
# its count as a scalar.
sub _whole ($n) {
    return undef unless blessed($n);
    my $op = $n->operation;
    return '@' if $n->is_my_array || $op eq 'ArrayLiteral' && defined $n->symbol && _is_list($n);
    return '%' if $n->is_named_hash;
    return $n->sigil if $n->is_package_aggregate || $op eq 'PostfixDeref' && ( $n->sigil // '' ) =~ /\A[\@%]\z/;
    return $n->shape('sigil') =~ /\A([\@%])\z/ ? $1 : undef if $op eq 'FieldAccess' && defined $n->shape('sigil');
    return undef;
}

# pick($test, $cond, $way) -> $way->(0) where $test holds, $way->(1) where not,
# EACH MADE IN ITS OWN BLOCK, as value() makes a ?:: a capture is read where
# its match ($cond) held, and a way perl does not take is not made.
sub pick ( $b, $test, $cond, $way ) {
    my $from = $b->{fn}{cur};
    my ( @start, @end, @v );
    for my $i ( 0, 1 ) {
        push @start, $b->new_block( $i ? 'else' : 'then' );
        local $b->{fn}{memo} = { $b->{fn}{memo}->%* };
        local $b->{fn}{rx_ok} = $cond ? _rx_arm( $b->{fn}{rx_ok}, $cond, $i ) : $b->{fn}{rx_ok};
        push @v, $way->($i);
        push @end, $b->{fn}{cur};
    }
    my $jb = $b->new_block('join');
    $from->{term} = [ 'condbr', $test, @start ];
    $_->{term} = [ 'br', $jb ] for @end;
    return $b->emit(op => 'Phi', type => '%Slot', inputs => \@v, attr => { from => \@end });
}

# ret_pick($want, $choice, $name) -> a choice a sub returns, the way it takes
# made in the caller's context.
sub ret_pick ($b, $want, $n, $name) {
    my ( $c, @arm ) = $n->inputs->@*;
    my $op = $n->operation;
    my ( $yes, $no ) = $op eq 'And' ? ( $arm[0], $c ) : $op eq 'TernaryExpr' ? @arm : ( $c, $arm[0] );
    out("sub $name returns a choice of a list and a value, as one value")
        if grep { blessed($_) && _is_list($_) && !defined _caller_way($_) } $yes, $no;
    my $test = $op eq 'DefinedOr' ? $b->emit(op => 'Defined', type => 'i1', inputs => [ $b->as( $b->value($c), '%Slot' ) ]) : $b->truth( $b->value($c) );
    return $b->pick( $test, $op eq 'TernaryExpr' ? $c : undef, sub ($i) { $b->ret_way( $want, $i ? $no : $yes ) } );
}

sub ret_way ($b, $want, $w) {
    # (a way of two readings, a list's and a scalar's: func's ret_two)
    if ( my $of = ( $b->{fn}{ret_two} // {} )->{ refaddr($w) } ) {
        return $b->ret_pick( $want, $of->{way}, 'it' ) if $of->{way};
        my $s = $of->{scalar};
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $b->as_list($w) ]);
        return $b->emit(op => 'Select', type => '%Slot', inputs => [ $want, $b->emit(op => 'ARef', type => '%Slot', inputs => [$copy]), $b->as( $b->value($s), '%Slot' ) ]);
    }
    if ( defined _caller_way($w) ) { return $b->ctx_way($want, $w) }

    return $b->ret_pick( $want, $w, 'it' ) if $w->operation =~ /\A(?:And|Or|DefinedOr|TernaryExpr)\z/ && _needs_context($w);
    my $one = sub ($v) {
        my $l = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'APush', type => 'void', inputs => [ $l, $v ]);
        return $b->emit(op => 'Select', type => '%Slot', inputs => [ $want, $b->emit(op => 'ARef', type => '%Slot', inputs => [$l]), $v ]);
    };
    if ( $w->operation eq 'Call' && ( $w->dispatch_kind // '' ) eq 'direct' && !_scalar_call($w) ) {
        my $t = $w->target;
        my $cf = blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
        my $r = $b->as($b->value($w), '%Slot');
        $cf //= blessed($t) && $t->can('graph') && $t->graph ? $b->{funcs}{ refaddr($t) } : undef;
        out('a merge returned with a call of no sub T2 made') unless $cf;
        # (of itself: whether it gives a list is known only once it is made)
        # (of itself: a merge returned, so a list's reference or its scalar -- set before its walk)
        return $cf->{listret} ? $r : $one->($r);
    }
    return $one->( $b->as($b->value($w), '%Slot') );
}

# IN-MEMORY HANDLES (perl's open on a reference): open(my $fh, "<", \"...")
# reads the string, open(my $fh, ">" or ">>", \my $buf) writes into $buf;
# DATA reads the program's __DATA__ text. A `my $fh` is a cell of this
# function holding the handle (undef until an open); it is read only as a
# handle -- any other use of it is refused where it is made. A file on disk
# is not T2's.
sub fh_cell ($b, $fh) {
    out('a filehandle that is not a `my $fh` (or DATA)')
        unless $b->opened_fh($fh);
    # (THE VARIABLE'S OWN STORAGE where any read of it here names one: a call
    # it is handed to, or a closure over it, reads it there)
    my ($at) = grep { $_->operation eq 'LexicalAccess' && $_->is_location && $_->symbol eq $fh->symbol && ( $_->targ // '' ) eq ( $fh->targ // '' ) }
        ( $b->{fn}{own_nodes} // [] )->@*;
    return $b->location($at) if $at;
    my $key = 'fh:' . $fh->symbol . '#' . ( $fh->targ // '' );
    return $b->{fn}{locs}{$key} //= $b->emit_entry(op => 'Alloca', type => '%Slot*', attr => { name => '$' . $fh->symbol });
}

# _opens_it($pad) -> the variable is read only as the target of an open.
sub _opens_it ($pad) {
    my @u = grep { blessed($_) } ( $pad->consumers // [] )->@*;
    return @u && !grep { !( $_->operation eq 'Ref' && !grep { !( $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'opens' ) } grep { blessed($_) } ( $_->consumers // [] )->@* ) } @u;
}

# opened_fh($v) -> $v is a read of a `my $fh` an open in this function fills.
sub opened_fh ($b, $v) {
    return 0 unless blessed($v) && $v->operation eq 'LexicalAccess' && ( $v->sigil // '' ) eq '$';
    my $key = ( $v->symbol // '' ) . '#' . ( $v->can('targ') ? $v->targ // '' : '' );
    return scalar grep { $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'opens' }
        grep { blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq q{LexicalAccess} && ( $_->inputs->[0]->symbol // '' ) . '#' . ( $_->inputs->[0]->can('targ') ? $_->inputs->[0]->targ // '' : '' ) eq $key }
        grep { $_->operation eq 'Call' } +( $b->{fn}{own_nodes} // [] )->@*;
}

# fh_handle($fh) -> the handle a filehandle operand names, where it is used:
# DATA's, an opened `my $fh`'s (its cell), or the value it is (a handle a
# sub returned, a copy) -- a print or close of what is no handle dies.
sub fh_handle ($b, $fh) {
    return $b->value($fh) if blessed($fh) && $fh->operation eq 'PostfixDeref';   # (looked up where it stands: fh_lookup)
    if ( my $left = blessed($fh) && $b->{fn}{memo}{ 'fh-left:' . refaddr($fh) } ) { return $left }   # (past its scope: scope_drop)
    if ( blessed($fh) && $fh->operation eq 'Constant' && ( $fh->const_type // '' ) eq 'glob' && ( $fh->value // '' ) =~ /\A(?:main::)?DATA\z/ ) {
        my $text = $Chalk::IR::Loader::DATA_SECTION // out('DATA in a program with no __DATA__ or __END__ text');
        return $b->emit(op => 'FhData', type => '%Slot', inputs => [ $b->const_str($text) ]);
    }
    return $b->emit(op => 'Load', type => '%Slot', inputs => [ $b->fh_cell($fh) ]) if $b->opened_fh($fh) || !blessed($fh) || $fh->operation eq 'Constant';
    return $b->as( $b->value($fh), '%Slot' );
}

# fh_lookup($deref) -> the handle a glob deref (B::SoN's `*`) looks up, made
# where it stands: perl's die there where the value is no handle -- caught, or
# on up, as a call's die is.
sub fh_lookup ($b, $deref) {
    my $h = $b->fh_handle( $deref->inputs->[0] );
    $b->emit(op => 'FhCheck', type => 'void', inputs => [$h],
        attr => { strict => ( $deref->strict ? 1 : 0 ), prints => ( $deref->soft ? 0 : 1 ), $b->deref_at($deref)->%* });
    $b->after_call;
    return $h;
}

# selects() -> the program selects a handle (select of one argument): a
# print to no handle goes to the one selected.
sub selects ($b) {
    return $b->{selects} //= scalar grep { $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'selects_output' }
        _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
}

# _after_close($version, $fh, \@nodes) -> the memory version $version stands
# on the control chain after the close of the handle $fh (a `my $fh` opened
# once among @nodes): back along the chain from it, straight, the close is met.
sub _after_close ($ver, $fh, $nodes) {
    my $sym = $fh->can('symbol') ? $fh->symbol // '' : '';
    my $is_fh = sub ($x) { blessed($x) && $x->operation eq 'LexicalAccess' && ( $x->symbol // '' ) eq $sym };
    my $opens = grep { $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'opens' && $is_fh->( $_->inputs->[0] ) } @$nodes;
    return 0 unless $opens == 1;
    my %been;
    for ( my $c = $ver; blessed($c) && !$been{ refaddr($c) }++; $c = $c->can('control_in') ? $c->control_in : undef ) {
        return 1 if $c->operation eq 'Call' && ( $c->builtin_kind // '' ) eq 'closes' && $is_fh->( $c->inputs->[0] );
    }
    return 0;
}

# io_value($Call) -> an operation on a handle, by what it does
# (builtin_kind): open, close, eof, readline, select of a handle, and
# four-argument select.
sub io_value ($b, $v) {
    my $name = $v->name;
    my $kind = $v->builtin_kind // '';
    my @in = grep { blessed($_) } $v->inputs->@*;
    # AN OP ON A HANDLE B::SoN DOES NOT PLACE (a close whose value is read, not
    # on the chain): where it runs against the others is not known.
    out("a $name B::SoN does not place on the chain") if $kind ne 'waits_for_handles' && !$v->is_pinned;
    # (a handle's open, print and close write a variable behind the reads of it)
    if ($kind eq 'opens') {
        out('an open of other than three arguments') unless @in == 3;
        my ($fh, $mode, $to) = @in;
        # (`:raw` is what T2's handles are: bytes, no layer)
        my $m = $mode->operation eq 'Constant' ? ( $mode->value // '' ) =~ s/\A(<|>|>>|\+>)\s*:raw\z/$1/r : '';
        my $h;
        my $ok;
        # (perl opens a nameless file for a literal undef)
        out('an open of undef') if $to->operation eq 'Constant' && !defined $to->value;
        my $path = sub () { $b->emit(op => 'FhPath', type => '%Str', inputs => [ $b->as( $b->value($to), '%Slot' ) ]) };
        if ( $m eq '<' && $to->operation eq 'Constant' && ( $to->const_type // '' ) eq 'ref' ) {
            $h = $b->emit(op => 'FhROpen', type => '%Slot', inputs => [ $b->const_str( $to->value ) ]);
        }
        # A FILE, read ("<" of a path: TapDiff's _slurp): the handle whatever
        # came of it, the open's value 1 or undef.
        elsif ( $m eq '<' && $to->operation ne 'Ref' ) {
            $h = $b->emit(op => 'FhFROpen', type => '%Slot', inputs => [ $path->() ]);
            $ok = $b->emit(op => 'FhOpened', type => '%Slot', inputs => [$h]);
        }
        elsif ( $to->operation eq 'Ref' && ( $m eq '>' || $m eq '>>' ) ) {
            my $var = $to->inputs->[0];
            out('an open for writing of what is not a `my` scalar')
                unless blessed($var) && $var->operation eq 'LexicalAccess' && ( $var->sigil // '' ) eq '$' && $var->is_location;
            # B::SoN versions no memory at a print to a handle: a read of the
            # variable before the close is one node with any read after the
            # open (a copy taken between two prints read what the last left).
            # Read only after a close, it is what the prints wrote: a read whose
            # memory version stands after the handle's close on the control
            # chain (the close itself, or a statement the chain reaches from
            # it), the handle opened once here.
            out('a variable a handle writes, read other than after a close')
                if ( $var->can('shared') && $var->shared )
                || grep { refaddr($_) != refaddr($var) && ( $_->symbol // '' ) eq $var->symbol && !_opens_it($_)
                          && !_after_close( $_->mem_in, $fh, $b->{fn}{own_nodes} ) }
                   grep { $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' } +($b->{fn}{own_nodes} // [])->@*;
            $h = $b->emit(op => 'FhWOpen', type => '%Slot', inputs => [ $b->location($var) ], attr => { trunc => $m eq '>' });
        }
        # A FILE, written, added to, or read and written (a path): the handle
        # whatever came of it, the open's value 1 or undef. (open(2)'s flags:
        # O_CREAT|O_TRUNC, or O_CREAT|O_APPEND, with O_WRONLY or O_RDWR.)
        elsif ( $to->operation ne 'Ref' && ( my $flags = { '>' => 577, '>>' => 1089, '+>' => 578 }->{$m} ) ) {
            $h = $b->emit(op => 'FhFOpen', type => '%Slot', inputs => [ $path->() ], attr => { flags => $flags });
            $ok = $b->emit(op => 'FhOpened', type => '%Slot', inputs => [$h]);
        }
        else { out('an open in a mode other than <, > or >>, or +> of a path (or < of a reference to other than a constant string)') }
        # A HANDLE REOPENED WHILE SELECTED: perl's select holds the glob (the
        # new handle), T2's the handle it was given (the old one).
        out('a handle opened again in a program that selects one')
            if $b->selects && 1 < grep { $_->operation eq 'Call' && ( $_->builtin_kind // '' ) eq 'opens'
                && blessed( $_->inputs->[0] ) && ( $_->inputs->[0]->symbol // '' ) eq ( $fh->symbol // '' ) } +($b->{fn}{own_nodes} // [])->@*;
        $b->emit(op => 'Store', type => 'void', inputs => [ $h, $b->fh_cell($fh) ]);
        return $ok // $b->emit(op => q{Const}, type => q{i64}, attr => { value => 1 });
    }
    if ($kind eq 'selects_output') {
        out('a select of other than one argument') unless @in == 1;
        my $x = $in[0];
        out('a select of undef (a `my $fh` never opened)') if $x->operation eq 'Constant' && !defined $x->value;
        my $used = $b->_value_read($v);
        return $b->emit(op => 'FhSelect', type => '%Slot', inputs => [ $b->fh_handle($x) ], attr => { used => $used })
            if $b->opened_fh($x);
        return $b->emit(op => 'SelectName', type => '%Slot', inputs => [ $b->as( $b->value($x), '%Slot' ) ], attr => { used => $used });
    }
    if ($kind eq 'waits_for_handles') {
        # select(undef, undef, undef, 0): no handles, no wait -- none ready.
        out('a four-argument select of handles or a wait') unless @in == 4
            && ( grep { $_->operation eq 'Constant' && !defined $_->value } @in[0 .. 2] ) == 3
            && $in[3]->operation eq 'Constant' && ( $in[3]->value // '' ) =~ /\A0+(?:\.0*)?\z/;
        return $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
    }
    out("a $name of no handle (of the last one read)") unless @in == 1;
    my $h = $b->fh_handle( $in[0] );
    return $b->emit(op => 'FhClose', type => 'i1', inputs => [$h]) if $kind eq 'closes';
    return $b->emit(op => 'FhEof', type => 'i1', inputs => [$h]) if $kind eq 'at_end';
    out("a $name T2 does not have") unless $kind eq 'reads_lines';   # (a handle's op the IR names that T2 has no emitter for)
    return $b->emit(op => 'FhReadlines', type => '%Array*', inputs => [$h]) if $b->type_of($v) eq '%Array*';
    return $b->emit(op => 'FhReadline', type => '%Slot', inputs => [$h]);
}

1;
