# ABOUTME: The LLVM builder's values: the LLVM type each value is (chosen once, here), the
# ABOUTME: node that computes it, truth and conversions (methods of Chalk::Target::LLVM::Builder).
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Builder;


# Undef and a Scalar nothing narrowed are each a %Slot: its tag says which.
our %SCALAR = (Int => 'i64', Num => 'double', Str => '%Str', Boolean => 'i1', Undef => '%Slot', Scalar => '%Slot');
our %ARITH  = (Add => 'add', Subtract => 'sub', Multiply => 'mul');
my %SCMP   = (StrEq => 'eq', StrNe => 'ne', StrLt => 'lt', StrGt => 'gt', StrLe => 'le', StrGe => 'ge');
# t2_strcase's mode, by the case T1 says a case function changes to (Call::case_change).
my %CASE_MODE = (upper => 0, lower => 1, upper_first => 2, lower_first => 3);
my $BIT    = qr/\A(?:BitAnd|BitOr|BitXor|Complement|LeftShift|RightShift)\z/;
our %CMP    = (NumLt => 'lt', NumGt => 'gt', NumLe => 'le', NumGe => 'ge', NumEq => 'eq', NumNe => 'ne');

# T2'S BUILTINS, by what T1 says they are -- never by name. Perl's facts
# about a builtin are Chalk::IR::Node::Call's, read from BuiltinTable and
# TypeLibrary: what it returns (result_type, may_be_undef), the kind of
# builtin it is (builtin_family) and what it does among its family
# (builtin_kind, number_kind, case_change), the state it reads or changes
# (reads_state, changes_state: where B::SoN pins it, walk makes it where it
# stands), a fact of one builtin (reads_call_stack, ends_program ...).
# What T2 makes of each kind is here.
#
# THE EMITTER of a builtin's value, by its family. (A builtin made
# elsewhere -- an array's, a hash's, a handle's, an object's -- is in
# array_value, hash_value, io_value, value.)
my %FAMILY_VALUE = (
    number    => 'number_value',
    path      => 'path_value',
    substring => 'substr_value',
    warning   => 'warn_value',
    scalar    => 'builtin_value',
);

# THE NODE that makes a number family's value, by what number it makes.
my %NUMBER_NODE = (integer_part => 'IntOf', random => 'Rand', absolute => 'AbsOf', numeral => 'HexOct');

# THE NODE that makes a path family's value, by what it asks of the path (a
# require, which loads the file, is made apart: path_value).
my %PATH_NODE = (is_directory => 'FtDir', is_present => 'FtIs', is_plain_file => 'FtFile', is_executable => 'FtExec', changes_directory => 'Chdir', makes_directory => 'Mkdir', size_in_bytes => q{FtSize});

# builtin_emitter($node) -> the name of T2's emitter of a builtin's value, by
# its family, else undef.
sub builtin_emitter ($v) {
    return undef unless $v->operation eq 'Call';
    my $fam = $v->builtin_family // return undef;
    return $FAMILY_VALUE{$fam};
}


# ustr($n) -> $n's value as a string that may be tagged utf8: for an op of the
# runtime that reads the tag (it is handed on to no other).
sub ustr ($b, $n) {
    my $v = $b->value($n);
    return $v->type eq '%Slot' ? $b->emit(op => 'SlotUstr', type => '%Str', inputs => [$v]) : $b->as($v, '%Str');
}

# _is_read_here($CellParam) -> does its closure use the cell, other than to hand it to a closure it makes?
sub _is_read_here ($param) {
    my @users = $param->consumers->@*;
    return scalar grep { $_->operation ne 'AnonSub' } @users;
}

# of_strings($op, $type, $node) -> $op of $node's two strings: of bytes, or
# (the op's S form) of what may be tagged utf8, where either is a %Slot's.
sub of_strings ($b, $op, $type, $v) {
    my @in = map { $b->value($_) } $v->inputs->@[0, 1];
    return $b->emit(op => $op, type => $type, inputs => [ map { $b->as($_, '%Str') } @in ]) unless grep { $_->type eq '%Slot' } @in;
    return $b->emit(op => $op . 'S', type => $type eq '%Str' ? '%Slot' : $type, inputs => [ map { $b->as($_, '%Slot') } @in ]);
}

# _uv_constant($Constant) -> where it is an integer past IV_MAX and within
# UV_MAX (a UV perl folded), its digits; else undef.
sub _uv_constant ($v) {
    return undef unless $v->operation eq 'Constant' && ( $v->const_type // '' ) eq 'integer';
    return uv_digits( $v->value // return undef );
}

# _is_utf8_constant($Constant) -> true where it is a string perl keeps as UTF-8.
sub _is_utf8_constant ($v) {
    return $v->operation eq 'Constant' && ( $v->const_type // '' ) eq 'string' && $v->is_utf8 ? 1 : 0;
}

# uv_digits($decimal) -> where an integer constant's decimal string is past
# IV_MAX and within UV_MAX (a UV), its digits (LLVM's i64 has no sign: it
# takes them as they are); else undef. Asked of its digits (an i64 holds it where an IV does:
# Chalk::IR::Analysis::Ranges::decimal_is_iv), never of an NV, which rounds past
# 2**53; a string of digits within UV_MAX numifies to that UV exactly.
sub uv_digits ($d) {
    my ($digits) = $d =~ /\A\+?0*(\d+)\z/ or return undef;
    return undef if Chalk::IR::Analysis::Ranges::decimal_is_iv($digits) || length $digits > 20 || length $digits == 20 && $digits gt '18446744073709551615';
    return $digits;
}

# _not_whole_constant($n) -> a numeric constant that is no whole number (0.5).
sub _not_whole_constant ($n) {
    $n = $n->inputs->[0] while blessed($n) && $n->operation eq 'Coerce' && blessed( $n->inputs->[0] );
    return 0 unless blessed($n) && $n->operation eq 'Constant' && defined $n->value;
    my $c = $n->value;
    return 0 unless $c =~ /\A\s*[-+]?(?:\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+(?:[eE][-+]?\d+)?)\s*\z/;
    my $d = 0 + $c;
    return $d == $d && $d != int($d) ? 1 : 0;
}

# value($t1) -> the T2 node for a T1 value, built once.
# not_died_here($n): refused where $n is a read that died in an eval whose way
# out is being made (close_eval): its value is past its die (audit 7, tf56).
sub not_died_here ($b, $n) {
    out('a value read on the way out of the eval it died in (what reads it is past its die)')
        if $b->{fn}{died_here} && blessed($n) && $b->{fn}{died_here}{ refaddr($n) };
}

sub value ($b, $v) {

    $b->not_died_here($v);
    if ( my $m = ( $b->{fn}{carried} // {} )->{ refaddr($v) } ) {
        out('a capture read where its match may have failed (perl reads the last match that succeeded)')
            unless $b->{fn}{carrying} || ( $b->{fn}{rx_ok} // {} )->{$m};
    }
    # (THE NAME OF A PACKAGE AGGREGATE A `local` SWAPS, read as the place --
    # no memory version: which aggregate it holds is the one there where the
    # read is made, each time, never the first read's -- fifth final audit, Q7)
    return $b->_value($v) if $b->swapped_place($v);
    my $is = $b->{fn}{memo}{ refaddr($v) } //= $b->_value($v);
    $b->check_type( $v, $is ) if $b->{check_types};
    return $is;
}

# THE TYPE CHECK (CHALK_T2_CHECK_TYPES): the kinds of value (t2_kind's bits)
# that a value of each type may be. A whole number may be a Num's double; true
# and false are 1 and "" here, which a string and a number may be too.
my %KINDS = (
    None => 0, Undef => 1, Boolean => 48, Int => 34, Num => 38, Str => 62, VString => 24, DualVar => 62,
    ArrayRef => 64, HashRef => 128, CodeRef => 256, ScalarRef => 512, LValueRef => 512, GlobRef => 1024,
    BlessedRef => 6144, Object => 2048, Regex => 4096, Ref => 8128,
);

# _gives_what_its_caller_wants($node) -> is it a call in the context that this sub is called in, or a merge with one?
sub _gives_what_its_caller_wants ( $v, $seen = {} ) {
    return 0 if !blessed($v) || $seen->{ refaddr($v) }++;
    return 1 if $v->operation eq 'Call' && ( $v->want // '' ) eq 'caller';
    return $v->operation eq 'Phi' && scalar grep { _gives_what_its_caller_wants( $_, $seen ) } $v->inputs->@*;
}

# check_type($node, $value) -> the program stops here, by name, if $value is
# not of $node's type: once in each block that reads it.
sub check_type ( $b, $v, $is ) {
    # (a call's list is one, though its type is that of the one value it has)
    return if $is->type ne '%Slot' || !$v->stamp || _is_list($v);
    # (nor is what a sub returns of a call made in its own context, alone or as a way of a merge)
    return if $b->{unread}{ refaddr($v) } || _gives_what_its_caller_wants($v);
    # (nor one that ends in `last` out of a block of ours: it gives nothing, and T2's comes back to say so)
    return if $v->operation eq 'Call' && grep { $_->operation eq 'Leave' } $v->consumers->@*;
    return if $b->{fn}{type_checked}{ $b->{fn}{cur}{label} }{ refaddr($v) }++;
    my $kinds = 0;
    for my $member ( $v->stamp->plain->members->@* ) {
        $kinds |= $KINDS{ $member->text } // return;   # (any scalar, or none that is known: nothing to ask)
    }
    my $msg = $v->operation . ' at ' . ( $v->can('file') && $v->file || '-' ) . ' line ' . ( $v->can('line') && $v->line || 0 ) . ' is no ' . $v->stamp_name;
    $b->{strs}{$msg} //= scalar keys $b->{strs}->%*;
    $b->emit(op => 'CheckType', type => 'void', inputs => [$is], attr => { kinds => $kinds, msg => $msg, id => $b->{strs}{$msg} });
    return;
}

# integer_value($v) -> arithmetic, negation or a comparison under `use integer`
# (pp_i_add & co.): each operand its SvIV, the result wrapped.
sub integer_value ($b, $v) {
    my $op = $v->operation;
    my $iv = sub ($x) { $x->type eq 'i64' ? $x : $b->emit(op => 'SlotIV', type => 'i64', inputs => [ $b->as($x, '%Slot') ]) };
    if ($op eq 'Negate') {
        my $x = $b->value( $v->inputs->[0] );
        return $b->emit(op => 'SlotNegInteger', type => '%Slot', inputs => [ $b->as($x, '%Slot') ]) if $b->type_of($v) eq '%Slot';
        return $b->emit(op => 'Arith', type => 'i64', attr => { op => 'sub' }, inputs => [ $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }), $iv->($x) ]);
    }
    my @in = map { $iv->( $b->value($_) ) } $b->num_operands($v);
    return $b->emit(op => 'Arith', type => 'i64', inputs => \@in, attr => { op => $ARITH{$op} }) if $ARITH{$op};
    return $b->emit(op => 'Cmp', type => 'i1', inputs => \@in, attr => { op => $CMP{$op} }) if $CMP{$op};
    if ($op eq 'NumCmp') {
        my ( $gt, $lt ) = map { $b->as( $b->emit(op => 'Cmp', type => 'i1', inputs => \@in, attr => { op => $_ }), 'i64' ) } qw(gt lt);
        return $b->emit(op => 'Arith', type => 'i64', inputs => [ $gt, $lt ], attr => { op => 'sub' });
    }
    out("a $op under `use integer`") unless $op eq 'Divide' || $op eq 'Modulo';
    my $msg = ( $op eq 'Divide' ? 'Illegal division by zero' : 'Illegal modulus zero' ) . ' at ' . ( $v->file // '-' ) . ' line ' . ( $v->line // 0 ) . ".\n";
    $b->{strs}{$msg} //= scalar keys $b->{strs}->%*;
    my $r = $b->emit(op => 'IntegerDivide', type => 'i64', inputs => \@in, attr => { fn => $op eq 'Divide' ? 't2_i_divide' : 't2_i_modulo', msg => $msg, id => $b->{strs}{$msg} });
    $b->after_call;   # (a zero divisor is a die: an eval's to catch)
    return $r;
}

# _integer_op($node) -> true for one under `use integer`, but a bitwise one
# (whose answer the pragma changes otherwise: _bit_op's).
sub _integer_op ($n) { return $n->can('integer') && $n->integer && $n->operation !~ $BIT }

sub _value ($b, $v) {
    return $b->integer_value($v) if _integer_op($v);
    # A COPY (B::SoN): its input's value. It is no place, so a call or an
    # alias list makes a fresh cell of it (arg_alias), not the input's.
    # (PERL'S IMMORTAL yes, no or undef, B::SoN's ReadOnly: its input's
    # value; aliased, it is read-only -- arg_alias)
    return $b->value( $v->inputs->[0] ) if $v->operation eq 'Copy' || $v->operation eq 'ReadOnly';
    # AN ALIAS LIST (B::SoN): the array's element scalars, taken here -- a
    # an array of aliases of its cells (an @_'s, t2_new_args), as perl pushes
    # them for a map or grep: a shift in the block moves none, a store
    # through one is seen.
    # A NEW OBJECT (a class's constructor): an empty hash blessed into its class.
    if ( $v->operation eq 'NewObject' ) {
        my $o = $b->emit(op => 'HNew', type => '%Slot');
        return $b->emit(op => 'Bless', type => '%Slot', inputs => [ $o, $b->const_str( $v->class_name ) ]);
    }
    if ( $v->operation eq 'AliasList' ) {
        # (`values`, a sort's, a reverse's: the hash's own, its operands' own)
        my $own = blessed( $v->inputs->[0] ) && $v->inputs->[0]->operation eq 'Call'
            && ( ( $v->inputs->[0]->lists_a_hash // '' ) eq 'values' || $v->inputs->[0]->reorders_list && !$v->is_of_new_scalars );
        out('an alias list of what a call hands on') if blessed( $v->inputs->[0] ) && $v->inputs->[0]->operation eq 'Call' && !$own && !$v->is_of_new_scalars;
        # (a slice's: the elements it names, aliased)
        # (and one item's, or a choice's: a list written out of their places)
        # (handed only to subs that copy their arguments, their values will do)
        my $strict = !$v->consumers->@* || grep { !( blessed($_) && $_->operation eq 'Call' && $_->is_sub_call && !$b->takes_aliases($_) ) } $v->consumers->@*;
        return do { local $b->{fn}{alias_strict} = $strict; local $b->{fn}{alias_writes} = $strict; local $b->{fn}{literal_cells} = 1; local $b->{fn}{of_alias_list} = 1; $b->alias_list( $v->inputs->[0] ) }
            if blessed( $v->inputs->[0] ) && ( $own || $v->inputs->[0]->operation =~ /\A(?:Slice|TernaryExpr)\z/
                || $v->inputs->[0]->operation eq 'ArrayLiteral' && !defined $v->inputs->[0]->symbol );
        my $a = $b->emit(op => 'NewArgs', type => '%Array*');
        $b->emit(op => 'AAppendAlias', type => 'void', inputs => [ $a, do { local $b->{fn}{writing} = 1; $b->array_of( $v->inputs->[0] ) } ]);
        return $a;
    }
    # $& $` $' $+ @- @+ %+: of the last match that succeeded -- B::SoN gives
    # them as package variables, of no match: never read as one.
    out( 'the match variable ' . ( $v->sigil // '$' ) . $v->symbol . ' (B::SoN ties it to no match)' )
        if $v->operation eq 'EntryDef' && ( $v->symbol // '' ) =~ /\A(?:[&`'+-]|\d+)\z/;
    if ($v->is_package_aggregate) {
        # A READ AT A MEMORY VERSION (B::SoN's mem_in; W10): a list flattening
        # the aggregate takes it as it is there -- a copy, made where the read
        # is (make_due), so a later store does not reach it. Without one
        # it is the place: the aggregate itself.
        return $b->pkg_agg($v) unless blessed( $v->mem_in );
        if ( $v->sigil eq '@' ) {
            my $a = $b->emit(op => 'NewArray', type => '%Array*');
            $b->emit(op => 'AAppend', type => 'void', inputs => [ $a, $b->pkg_agg($v) ]);
            return $a;
        }
        my $h = $b->emit(op => 'HNew', type => '%Slot');
        $b->emit(op => 'HFromArray', type => 'void', inputs => [ $h, $b->emit(op => 'HPairs', type => '%Array*', inputs => [ $b->pkg_agg($v) ]) ]);
        return $h;
    }
    # A SCALAR WHOSE METAOBJECT IS CHALK'S ($$): what its FETCH answers.
    # ($! IS A DUALVAR -- errno's number, its message as a string -- and its
    # FETCH answers the message: read only where every use is as a string
    # (`die "...: $!"`); else refused, until the dualvar type is chalk's.)
    # (Its NUMBER where it is only put back, as a `local $!` does.)
    if ( _is_status($v) ) { return $b->emit( op => 'Status', type => '%Slot' ) }
    if ( $v->operation eq 'EntryDef' && $v->metaobject_class && ( $v->sigil // '' ) eq '$' ) {
        return $b->as( $b->emit( op => 'Errno', type => 'i64' ), '%Slot' ) if $v->symbol eq '!' && _only_put_back($v);
        out('$! read other than as a string (its number and its message are one dualvar)')
            if $v->symbol eq '!'
            && grep { $_->operation ne 'Coerce' || ( $_->to_repr // '' ) ne 'Str' }
               grep { $_->is_pinned || $_->consumers->@* }    # (a dead floating node is no use: the wire leaves merges nothing reads)
               grep { grep { blessed($_) && refaddr($_) == refaddr($v) } $_->inputs->@* } $v->consumers->@*;
        return $b->special_load($v);
    }
    return $b->special_hash($v) if $v->operation eq 'EntryDef' && $v->metaobject_class;
    return $b->special_scalar($v) if $v->operation eq 'EntryDef' && $v->special_scalar;
    # $AUTOLOAD: a package scalar perl writes (a call an AUTOLOAD answers sets
    # it -- call), the program reads.
    return $b->mop_load( $b->scalar_addr($v) )
        if $v->operation eq 'EntryDef' && ( $v->sigil // '' ) eq '$' && ( $v->symbol // '' ) eq 'AUTOLOAD';
    # $] IS THE VERSION OF THE PERL T2 IS: the one compiling (whose semantics it
    # keeps), read-only.
    return $b->as( $b->const_str("$]"), $b->type_of($v) )   # (its text: "5.042000")
        if blessed($v) && $v->operation eq 'EntryDef' && ( $v->sigil // '' ) eq '$' && ( $v->symbol // '' ) eq ']' && ( ( $v->can('package') ? $v->package : undef ) // 'main' ) eq 'main';
    # THE LITERAL A PACKAGE AGGREGATE WAS STORED FROM is how B::SoN gives a
    # later read of the name: read as the aggregate, which a push or another
    # sub may have changed since (a copy of the literal printed "1 2" for "1 2 3").
    if (my $t = $v->stored_whole_into) { return $b->pkg_agg($t) }
    # A qr// VALUE (a regex constant read as a value): an object of class Regexp.
    return $b->qr_value($v) if $v->operation eq 'Constant' && ( $v->const_type // '' ) eq 'regex';
    return $b->const_ref($v) if $v->operation eq 'Constant' && ( $v->const_type // '' ) eq 'ref';
    # A PRINT THAT RAN AS A STATEMENT (in an arm of && or ||) read as a value
    # after the join: perl's print returns 1, and the merge reads it only on
    # the path where it ran.
    if ($v->operation eq 'Print' && $v->can('control_in') && blessed($v->control_in)) {
        out('a print to a handle read as a value past where it ran') if $b->print_to_handle($v);
        return $b->emit(op => 'Const', type => 'i64', attr => { value => 1 });
    }
    # AN ARGUMENT READ (a shift, $_[N], a signature parameter) is the argument.
    if (my $arg = $b->{fn}{args}{ refaddr($v) }) { return $arg }
    # (A PLACE OF A `my (...) = @_` TARGET -- an array item of a foreach or
    # map list, B::SoN's alias -- is that target: the same variable)
    if ($b->{fn}{argsarr} && $v->operation eq 'LexicalAccess' && $v->place) {
        my $k = ( $v->sigil // '' ) . ( $v->symbol // '' );
        my ($t) = grep { blessed($_) && $_->operation eq 'LexicalAccess' && !$_->place && ( $_->sigil // '' ) . ( $_->symbol // '' ) eq $k }
            map { $_->inputs->@[ 0 .. $_->inputs->$#* - 1 ] }
            grep { $_->is_args_list_assign } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} );
        return $b->value($t) if $t;
    }
    # (a read after the Assign takes it as input; a target read is its input)
    if ($b->{fn}{argsarr} && $v->operation eq 'LexicalAccess'
        && ( my ($as) = ( ( grep { blessed($_) && $_->is_args_list_assign } $v->inputs->@* ),
                          ( grep { blessed($_) && $_->is_args_list_assign && grep { blessed($_) && refaddr($_) == refaddr($v) } $_->inputs->@[ 0 .. $_->inputs->$#* - 1 ] } ( $v->consumers // [] )->@* ) ) )) {
        out('a read of `my (...) = @_` in a sub that shifts @_') if $b->{fn}{args_mutated};
        return $b->args_elem($as, $v);
    }
    my $op = $v->operation;
    # A VARIABLE A LIST ASSIGN BINDS (binds_a_list), read before anything made it be bound.
    if ( $op eq 'LexicalAccess' && ( my ($l) = grep { blessed($_) && $_->binds_a_list && grep { blessed($_) && refaddr($_) == refaddr($v) } $_->inputs->@[ 0 .. $_->targets - 1 ] } ( $v->consumers // [] )->@* ) ) {
        $b->bind_list($l);
        return $b->{fn}{memo}{ refaddr($v) } // out('a variable a list assign binds, read as it is bound');
    }
    # (and its count, `my $n = ( my ($x, $y) = @$r )`)
    if ( $v->binds_a_list ) { $b->bind_list($v); return $b->{fn}{memo}{ refaddr($v) } // out('a list assign that binds, read as it is bound') }
    my $ty = $b->type_of($v);
    # A `my $fh` AN OPEN FILLS, read as a value: the handle in its cell.
    return $b->fh_handle($v) if $b->opened_fh($v);
    if ($op eq 'Call' && ( $v->dispatch_kind // '' ) eq 'direct') { return $b->call($v) }
    if ($op eq 'Call' && ( $v->dispatch_kind // '' ) =~ /\A(?:method|dynamic_method)\z/) { return $b->method_call($v) }
    # __SUB__ (runcv) IN A CLOSURE: its own code value, over its own cells
    # (%env) -- a new one, so only where nothing sees its identity: the code
    # of a call, its one use (`__SUB__->(...)`).
    if ($op eq 'Call' && ( $v->dispatch_kind // '' ) eq 'builtin' && $v->is_current_sub) {
        my $fn = ( $b->{fn}{in_func} ? $b->{fn} : undef );
        out('__SUB__ outside a sub, or in a method') if !$fn || $fn->{self_arg} || $b->{fn}{self};
        out('__SUB__ used other than as the code of a call')
            if grep { blessed($_) && !( $_->operation eq 'Call' && ( $_->dispatch_kind // '' ) eq 'indirect' && refaddr( $_->inputs->[0] // 0 ) == refaddr($v)
                                         && !grep { blessed($_) && refaddr($_) == refaddr($v) } $_->inputs->@[ 1 .. $_->inputs->$#* ] ) }
                ( $v->consumers // [] )->@*;
        # (a named sub, or one called directly, has no cells: its one code value, as code_ref's)
        $fn->{coderef} = 1 unless $b->{fn}{env};
        return $b->emit(op => 'CodeNamed', type => '%Slot', attr => { fn => $fn->{name} }) unless $b->{fn}{env};
        return $b->emit(op => 'CodeNew', type => '%Slot', inputs => [ $b->{fn}{env} ], attr => { fn => $fn->{name} });
    }
    if ($op eq 'Call' && ( $v->dispatch_kind // '' ) eq 'indirect') {
        my ($code, @args) = $v->inputs->@*;
        return $b->code_call($v, $b->as($b->value($code), '%Slot'), @args);
    }
    if ($op eq 'MakeCell' && blessed( $v->inputs->[0] ) && $v->inputs->[0]->operation eq 'LexicalAccess'
        && ( $v->inputs->[0]->sigil // '' ) =~ /\A[\@%]\z/) {
        # A `my` ARRAY OR HASH A CLOSURE CAPTURES: its cell holds a reference
        # to the variable's one storage (made at the function's entry), which
        # the closure reaches through it (array_var, hash_var). Made where the
        # variable is: one a loop or an arm renews is a new one each time.
        my ($pad, $ver) = ( $v->inputs->[0], $v->mem_in );
        my $at = blessed($ver) ? $b->{fn}{at}{ refaddr($ver) } : undef;
        my $depth = defined $at ? $at : blessed($ver) && $ver->operation eq 'MemStart' ? 0 : $b->{fn}{depth};
        # (its storage is made at the entry, one a call: wrong only for one a
        # loop renews each pass -- B::SoN's fresh_each_pass. Where its version
        # is not placed yet -- a loop's merge, the cell first asked for in a
        # later loop -- the depth is where it is used, not made: WireReads' %cons)
        out('an aggregate captured in a loop body') if $depth && $v->fresh_each_pass && !$b->fresh_var($pad);
        my $id = $pad->name . '#' . ( $pad->can('targ') ? $pad->targ // '' : '' );
        return $b->fresh_cell( $pad, $pad->sigil . $id ) if $b->fresh_var($pad);
        my $key = 'cell' . $id;
        return $b->{fn}{locs}{$key} //= do {
            my $agg = $pad->sigil eq '@' ? $b->array_var($pad) : $b->hash_var($pad);
            my $c = $b->emit_entry_end(op => 'HeapCell', type => '%Slot*', attr => { name => $pad->name });
            my $r = $pad->sigil eq '@' ? $b->emit_entry_end(op => 'ARef', type => '%Slot', inputs => [$agg]) : $agg;
            $b->emit_entry_end(op => 'Store', type => 'void', inputs => [ $r, $c ]);
            $c;
        };
    }
    # A FOREACH'S VARIABLE A CLOSURE CAPTURES is the element itself: the cell
    # is the array's own scalar, taken where the closure is made.
    return $b->emit(op => 'ElemCell', type => '%Slot*', inputs => [ $b->arg_alias( $v->inputs->[0] ) ], attr => { written => $v->captured_written })
        if $op eq 'MakeCell' && $v->of_element;
    # A FILE'S SCALAR A SUB'S CLOSURE CAPTURES: the file's one storage.
    return $b->location( $v->inputs->[0] ) if $op eq 'MakeCell' && blessed( $v->inputs->[0] ) && $v->inputs->[0]->operation eq 'LexicalAccess' && $v->inputs->[0]->file && ( $v->inputs->[0]->sigil // '' ) eq '$';
    if ($op eq 'MakeCell') {
        # THE CELL IS THE VARIABLE'S OWN STORAGE (the maker reads and writes it
        # as the closure does). A variable a loop renews, captured in it, is a
        # new one each pass: not this (one storage per call).
        # (A LEXICAL SUB perl captures, `&_f`, that no closure reads -- each
        # calls it directly, as a named sub: a cell that holds nothing. One that
        # only hands it to a closure of its own does not read it.)
        my $nm = $v->can('cell_name') ? $v->cell_name // '' : '';
        my $var = _cell_variable( $b, $v );
        if ( !$var && $nm =~ /\A&/
            && !grep { $_->operation eq 'CellParam' && ( $_->name // '' ) eq $nm && _is_read_here($_) } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) {
            return $b->emit_entry_end(op => 'HeapCell', type => '%Slot*', attr => { name => $nm });
        }
        # (A METHOD'S $self it reads nowhere itself: the invocant, in a cell)
        if ( !$var && $nm eq '$self' && $b->{fn}{self} ) {
            return $b->{fn}{locs}{'cell$self'} //= do {
                my $c = $b->emit_entry_end(op => 'HeapCell', type => '%Slot*', attr => { name => $nm });
                $b->emit_entry_end(op => 'Store', type => 'void', inputs => [ $b->{fn}{self}, $c ]);
                $c;
            };
        }
        out('a captured variable that is not one kept in memory') unless $var;
        # WHERE THE CELL IS MADE, not where it is first used: the aggregate
        # arm's rule. A closure made at the top and called in an arm or a
        # loop (`if (...) { $add->(5) }`) asked for its cell there, and was
        # refused as one captured in the arm.
        my $ver = $v->mem_in;
        my $at = blessed($ver) ? $b->{fn}{at}{ refaddr($ver) } : undef;
        my $depth = defined $at ? $at : blessed($ver) && $ver->operation eq 'MemStart' ? 0 : $b->{fn}{depth};
        # (one its loop renews each pass is the pass's own cell: fresh_cell)
        out('a variable captured in a loop body') if $depth && $v->fresh_each_pass && !$b->fresh_var($var);
        return $b->location($var);
    }
    if ($op eq 'CellParam') {
        my $env = $b->{fn}{env} // out('a captured variable outside a closure');
        my $ix = $b->emit(op => 'Const', type => 'i64', attr => { value => $v->index });
        return $b->emit(op => 'EnvGet', type => '%Slot*', inputs => [ $env, $ix ]);
    }
    if ($op eq 'CellRead') {
        return $b->emit(op => 'Load', type => '%Slot', inputs => [ $b->value( $v->inputs->[0] ) ]);
    }
    if ($op eq 'AnonSub') { return $b->code_value($v) }
    # wantarray: the main program's is undef (no caller). A sub's is its
    # caller's context, which may be void (undef): T2 holds list or scalar only.
    # (in a sub: the context its call was made in, threaded in -- 1, "" or undef)
    if ($op eq 'Wantarray') {
        return $b->emit(op => 'Undef', type => '%Slot') unless $b->{fn}{in_func};
        my ( $want, $void ) = ( $b->{fn}{fn_ctx} // out('wantarray with no context read') )->@*;
        my $ls = $b->emit(op => 'Select', type => '%Slot', inputs => [ $want,
            $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => 1 }), '%Slot' ), $b->as( $b->const_str(''), '%Slot' ) ]);
        return $b->emit(op => 'Select', type => '%Slot', inputs => [ $void, $b->emit(op => 'Undef', type => '%Slot'), $ls ]);
    }
    # A push B::SoN left off the chain, a body's last statement (an ADJUST's):
    # made where its value is wanted -- its Return, the only use allowed.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'adds_last' && !$v->is_pinned) {
        out('a push off the chain used other than by a return')
            if grep { blessed($_) && $_->operation ne 'Return' } ( $v->consumers // [] )->@*;
        $b->array_stmt($v);
        return $b->{fn}{memo}{ refaddr($v) };
    }
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'blesses') {
        my @in = $v->inputs->@*;
        # ONE ARGUMENT blesses into the package the bless is in: not known here.
        out('a bless of one argument') unless @in == 2;
        return $b->emit(op => 'Bless', type => '%Slot',
            inputs => [ $b->as($b->value($in[0]), '%Slot'), $b->as($b->value($in[1]), '%Str') ]);
    }
    # blessed($x): the class a reference was blessed into, else undef.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'class_name') {
        my @in = grep { blessed($_) } $v->inputs->@*;
        out('a blessed of other than one argument') unless @in == 1;
        return $b->emit(op => 'ClassOf', type => '%Slot', inputs => [ $b->as($b->value($in[0]), '%Slot') ]);
    }
    # reftype($x): what a reference refers to (HASH, ARRAY, CODE, SCALAR, REF,
    # REGEXP), its class aside; undef for what is no reference. No bless
    # changes it, so it is no read of the class; the memory version B::SoN
    # reads it at is not an operand.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'referent_type') {
        my @in = grep { blessed($_) } $v->inputs->@*;
        out('a reftype of other than one argument') unless @in == 1;
        return $b->emit(op => 'ReferentType', type => '%Slot', inputs => [ $b->as($b->value($in[0]), '%Slot') ]);
    }
    # refaddr($x): the address of what a reference refers to, overloading
    # aside; undef for what is no reference.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'referent_address') {
        my @in = grep { blessed($_) } $v->inputs->@*;
        out('a refaddr of other than one argument') unless @in == 1;
        return $b->emit(op => 'ReferentAddress', type => '%Slot', inputs => [ $b->as($b->value($in[0]), '%Slot') ]);
    }
    # $$r: what the variable r refers to holds; perl's die where r is no SCALAR
    # reference (a string under strict refs; undef too), its eval's to catch.
    # A FOREACH ALIAS READ (B::SoN's ${ \ $_[i] }, a guard of its existence
    # around it): the deref of a reference to an element is that element.
    if ( $op eq 'PostfixDeref' && ( my $el = $v->alias_element ) ) {
        # (the list is taken once: each later read -- past a call, of `$c ?
        # $h->%* : $a->@*` -- is of the same list, not of the state there)
        my $arr = $b->{fn}{memo}{ 'foreach-list:' . refaddr( $el->inputs->[0] ) } //= $b->list_read_array( $el->inputs->[0] );
        return $b->as( $b->emit(op => 'AGet', type => '%Slot', inputs => [ $arr, $b->as( $b->value( $el->inputs->[1] ), 'i64' ) ]), $ty );
    }
    return $b->fh_lookup($v) if $op eq 'PostfixDeref' && ( $v->sigil // '' ) eq '*';
    if ($op eq 'PostfixDeref' && ( $v->sigil // '' ) eq '$') {
        my $at = $b->deref_at($v);
        my $r = $b->emit(op => 'SDeref', type => '%Slot', inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ],
            attr => { strict => ( $v->can('strict') && $v->strict ? 1 : 0 ), %$at });
        $b->after_call;
        return $b->as($r, $ty);
    }
    # localtime(TIME) (now where there is none): libc's localtime_r -- its
    # nine fields in a list, ctime's text in scalar context.
    if ($op eq 'Call' && $v->gives_local_time) {
        my @a = grep { blessed($_) } $v->inputs->@*;
        out('a localtime of more than one argument') if @a > 1;
        $b->list_only($v, 'a localtime list') if $ty eq '%Array*';
        my $t = @a ? $b->as($b->value($a[0]), 'i64') : $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
        my $now = $b->emit(op => 'Const', type => 'i1', attr => { value => @a ? 0 : 1 });
        return $b->emit(op => 'LocalTime', type => $ty, inputs => [ $t, $now ]);
    }
    # qx`CMD` / readpipe IN SCALAR CONTEXT: all the command printed (t2_qx).
    # In a list (its lines) it is not T2's; nor a program reading $? (sh's,
    # not perl's own, where the command is not found). Printed, the lines are
    # the whole text.
    if ($op eq 'BacktickExpr') {
        out('a qx in list context') if _is_list($v);
        out('a qx where the program reads $?') if grep { _is_status($_) && !_only_put_back($_) } _all_nodes($b->{mop}, $b->{fn}{ret});
        my ($cmd) = grep { blessed($_) } $v->inputs->@*;
        out('a qx of no command') unless $cmd;
        return $b->as($b->emit(op => 'Qx', type => '%Str', inputs => [ $b->as($b->value($cmd), '%Str') ]), $ty);
    }
    if ($op eq 'RefType') {
        # A REFERENCE TO A GLOB is of type GLOB (its address is the stash's: not made).
        return $b->const_str('GLOB') if _glob_of( $v->inputs->[0] );
        return $b->emit(op => 'RefType', type => '%Str', inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ]);
    }
    # A READ OF A VARIABLE KEPT IN MEMORY: a load, where it is first used (or
    # earlier, before a store that replaces its version: make_due).
    if ($op eq 'LexicalAccess' && $v->is_location) {
        return $b->as($b->emit(op => 'Load', type => '%Slot', inputs => [ $b->location($v) ]), $ty);
    }
    if (my $h = $b->hash_value($v, $op)) { return $h }
    if (my $arr = $b->array_value($v, $op)) { return $arr }
    if ($op eq 'FieldAccess') {
        my ($key, $sg) = $b->field_of($v);
        my $self = $b->{fn}{self} // out('a field outside a method');
        out('a field read of no one version') if $b->{unversioned}{ refaddr($v) };
        my $slot = $b->emit(op => 'HGet', type => '%Slot', inputs => [ $self, $b->const_str($key) ]);
        # A FIELD ARRAY OR HASH READ WHOLE AT A MEMORY VERSION (B::SoN's
        # mem_in): a copy as it is there, made where the read is
        # (make_due) -- `my @a = @f; push @f, 2` keeps @a. Without one it
        # is the place: the field's own aggregate.
        if ( $sg ne '$' && blessed( $v->mem_in ) ) {
            if ( $sg eq '@' ) {
                my $a = $b->emit(op => 'NewArray', type => '%Array*');
                $b->emit(op => 'AAppend', type => 'void', inputs => [ $a, $b->emit(op => 'ADeref', type => '%Array*', inputs => [$slot]) ]);
                return $a;
            }
            my $h = $b->emit(op => 'HNew', type => '%Slot');
            $b->emit(op => 'HFromArray', type => 'void', inputs => [ $h, $b->emit(op => 'HPairs', type => '%Array*', inputs => [$slot]) ]);
            return $h;
        }
        return $sg eq '@' ? $b->emit(op => 'ADeref', type => '%Array*', inputs => [$slot]) : $slot;
    }
    if ($v->is_package_scalar) {
        out('a package scalar read of no one version') if $b->{unversioned}{ refaddr($v) };
        return $b->emit(op => 'AliasVal', type => '%Slot', inputs => [ $b->topic_raw ]) if $b->is_topic($v) && $b->topic_alias;
        return $b->mop_load( $b->scalar_addr($v) );
    }
    # `defined &{EXPR}` (B::SoN's sub_defined(value, package)): a code value's
    # sub is defined; a name is looked up in its package's stash (the
    # statement's, unless it names one) -- make_mop put every sub there.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'sub_defined') {
        my ( $x, $pkg ) = grep { blessed($_) } $v->inputs->@*;
        my $d = $b->emit(op => 'SubDefined', type => 'i1', inputs => [ $b->as( $b->value($x), '%Slot' ), $b->as( $b->value($pkg), '%Str' ) ]);
        return $b->as($d, $ty);
    }
    # `+ - *` OF WHAT MAY BE AN OBJECT whose class overloads it by method name
    # (B::SoN's overload_binop(key, a, b)): t2_ov_binop calls the handler the
    # operand's class resolves (a's, then b's swapped), else does the op.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'overloaded_op') {
        my ( $k, $x, $y ) = grep { blessed($_) } $v->inputs->@*;
        my $r = $b->emit(op => 'OvBinop', type => '%Slot', inputs => [ $b->as( $b->value($k), '%Str' ), $b->as( $b->value($x), '%Slot' ), $b->as( $b->value($y), '%Slot' ) ]);
        return $b->as($r, $ty);
    }
    if ($op eq 'Call' && $v->quotes_metacharacters) {
        my ($s) = grep { blessed($_) } $v->inputs->@*;
        return $b->emit(op => 'QuoteMeta', type => '%Str', inputs => [ $b->as($b->value($s), '%Str') ]);
    }
    if ($op eq 'Call' && $v->changes_case) {
        # ASCII CASE: past ASCII perl's case is a character's (a stop there, t2_strcase).
        my @a = grep { blessed($_) } $v->inputs->@*;
        out('a case change of other than one argument') unless @a == 1;
        my $m = $b->emit(op => 'Const', type => 'i64', attr => { value => $CASE_MODE{ $v->case_change } });
        return $b->emit(op => 'StrCase', type => '%Str', inputs => [ $b->as($b->value($a[0]), '%Str'), $m ]);
    }
    if ($op eq 'Length') {
        # perl's length counts characters; T2's strings are bytes, a string
        # constant's one a character (each below 0x100, the Printer's
        # byte_length; a wider one refused) -- and a qx's undecoded bytes are
        # perl's characters too: the same count.
        my $in0 = $v->inputs->[0];
        # LENGTH OF AN ARRAY is its count (the IR's Length of an Array/ArrayRef).
        return $b->as($b->emit(op => 'ALen', type => 'i64', inputs => [ $b->array_of($in0) ]), $ty)
            if $in0->stamp_is(qw(Array ArrayRef)) || $b->type_of($in0) eq '%Array*'; # static type
        my $x = $b->value($in0);
        return $b->emit(op => 'SlotLength', type => '%Slot', inputs => [ $b->as($x, '%Slot') ]) if $ty eq '%Slot';
        return $b->emit(op => 'StrLen', type => 'i64', inputs => [ $b->as($x, '%Str') ]);
    }
    if ($op eq 'Not') {
        # perl's !: the operand's truth, inverted.
        my $x = $b->as($b->value($v->inputs->[0]), 'i1');
        my $f = $b->emit(op => 'Const', type => 'i1', attr => { value => 0 });
        return $b->as($b->emit(op => 'Cmp', type => 'i1', attr => { op => 'eq' }, inputs => [ $x, $f ]), $ty);
    }
    if ($op eq 'Defined') {
        return $b->emit(op => 'Defined', type => 'i1', inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ]);
    }
    if ($op eq 'Increment' || $op eq 'Decrement') {
        # perl's ++ (a string's magic increment too) and --, on a scalar.
        return $b->as($b->emit(op => 'SlotStep', type => '%Slot', attr => { op => $op eq 'Increment' ? 'inc' : 'dec' },
            inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ]), $ty);
    }
    if ($op eq 'Constant') {
        my $c = $v->value;
        # AN INTEGER PAST IV_MAX (a UV perl folded, `~5`, `9223372036854775807 + 1`)
        # is a UV: printed as an i64 it wrapped (-6 for 18446744073709551610).
        if ( defined( my $u = _uv_constant($v) ) ) {
            return $b->as( $b->emit(op => 'ConstUV', type => '%Slot', attr => { value => $u }), $ty );
        }
        # A STRING PERL KEEPS AS UTF-8 is a character string: its UTF-8,
        # tagged so. (An op that takes bytes only stops at it, by name.)
        if ( _is_utf8_constant($v) ) {
            my $bytes = $c;
            utf8::encode($bytes);
            $b->{strs}{$bytes} //= scalar keys $b->{strs}->%*;
            return $b->emit(op => 'ConstUtf8', type => '%Slot', attr => { value => $bytes, id => $b->{strs}{$bytes} });
        }
        return $b->emit(op => 'Undef', type => '%Slot') if $ty eq '%Slot';
        # (one past what a UV holds, or below IV_MIN, typed an integer: no i64 holds it)
        out('an integer constant past what an i64 holds') if $ty eq 'i64' && defined $c && $c =~ /\A[-+]?\d+\z/ && !Chalk::IR::Analysis::Ranges::decimal_is_iv($c);
        return $b->emit(op => 'Const', type => $ty, attr => { value => $c }) if $ty ne '%Str';
        $b->{strs}{$c} //= scalar keys $b->{strs}->%*;
        return $b->emit(op => 'ConstStr', type => '%Str', attr => { value => $c, id => $b->{strs}{$c} });
    }
    if ( my $m = builtin_emitter($v) ) { return $b->$m($v, $ty) }
    if ($op eq 'Coerce') {
        # TO Undef IS NOT A CONVERSION: undef has no value to convert into, and
        # boxing the value would keep it.
        out('a coercion to Undef') if ( $v->to_repr // '' ) eq 'Undef';
        return $b->emit(op => 'Numify', type => '%Slot', inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ])
            if $ty eq '%Slot' && $v->stamp_is('Num'); # static type
        # A GLOB READ AS A STRING is its name: *main::x.
        if ( my $g = _glob_name( $v->inputs->[0] ) ) {
            out('a glob read as other than a string') unless $v->stamp_is('Str');   # static type
            return $b->as( $b->const_str("*$g"), $ty );
        }
        # (A HASH READ WHOLE, as one value: how many keys)
        return $b->as( $b->emit(op => 'HCount', type => 'i64', inputs => [ $b->hash_of( $v->inputs->[0] ) ]), $ty )
            if $ty ne '%Array*' && ( _whole( $v->inputs->[0] ) // '' ) eq '%';
        return $b->as( $b->emit(op => 'AsBytes', type => '%Slot', inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ]), $ty )
            if $v->to_bytes;
        return $b->emit(op => 'Stringify', type => '%Slot', inputs => [ $b->as($b->value($v->inputs->[0]), '%Slot') ])
            if $ty eq '%Slot' && $v->stamp_is('Str'); # static type
        return $b->as($b->value($v->inputs->[0]), $ty);
    }
    if ($op eq 'Divide') {
        # A DIVISION T1 TYPED Int is T1's error (7/2 is 3.5): not truncated here.
        out('a Divide typed Int') if $ty eq 'i64';
        # PERL DIVIDES AS NUMBERS and dies on a zero divisor, naming where --
        # but two integers whose quotient is exact, the left past 2**53, as
        # integers (pp_divide): that is t2_slot_div's, at run time.
        my $msg = "Illegal division by zero at " . ( $v->can('file') && $v->file // '-' )
                 . " line " . ( $v->can('line') && $v->line // 0 ) . ".\n";
        $b->{strs}{$msg} //= scalar keys $b->{strs}->%*;
        if ( $ty eq '%Slot' ) {
            my $q = $b->emit(op => 'SlotDiv', type => '%Slot',
                inputs => [ map { $b->as($b->value($_), '%Slot') } $b->num_operands($v) ],
                attr => { msg => $msg, id => $b->{strs}{$msg} });
            $b->after_call;
            return $q;
        }
        my $q = $b->emit(op => 'Div', type => 'double',
            inputs => [ map { $b->as($b->value($_), 'double') } $b->num_operands($v) ],
            attr => { msg => $msg, id => $b->{strs}{$msg} });
        $b->after_call;   # (a zero divisor is a die: an eval's to catch)
        return $b->as($q, $ty);
    }
    if ($op eq 'Modulo') {
        # PERL'S % IS OF INTEGERS, its sign the right side's, and dies on zero.
        # Of what a %Slot holds -- a UV, an NV past what an i64 holds -- on UVs
        # or by fmod, as pp_modulo, at run time.
        my $msg = "Illegal modulus zero at " . ( $v->can('file') && $v->file // '-' )
                 . " line " . ( $v->can('line') && $v->line // 0 ) . ".\n";
        $b->{strs}{$msg} //= scalar keys $b->{strs}->%*;
        if ( $ty ne 'i64' ) {
            my $r = $b->emit(op => 'SlotMod', type => '%Slot',
                inputs => [ map { $b->as($b->value($_), '%Slot') } $b->num_operands($v) ],
                attr => { msg => $msg, id => $b->{strs}{$msg} });
            $b->after_call;
            return $b->as( $r, $ty );
        }
        my $r = $b->emit(op => 'Mod', type => 'i64',
            inputs => [ map { $b->as($b->value($_), 'i64') } $b->num_operands($v) ],
            attr => { msg => $msg, id => $b->{strs}{$msg} });
        $b->after_call;   # (a zero modulus is a die: an eval's to catch)
        return $r;
    }
    # `ref \$x` (B::SoN's reftype_of_ref): what kind of thing $x holds.
    if ($op eq 'Call' && ( $v->builtin_kind // '' ) eq 'referent_kind') {
        return $b->as( $b->emit(op => 'KindOfRef', type => '%Slot', inputs => [ $b->as( $b->value( $v->inputs->[0] ), '%Slot' ) ]), $ty );
    }
    # -x: perl's, on the value it has at run time (t2_slot_neg) -- of an i64
    # T1's intervals prove is not IV_MIN (whose negation is a UV), sub i64 0, x.
    if ($op eq 'Negate') {
        return $b->emit(op => 'Arith', type => 'i64', attr => { op => 'sub' },
            inputs => [ $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }), $b->as( $b->value( $v->inputs->[0] ), 'i64' ) ])
            if $ty eq 'i64';
        return $b->as( $b->emit(op => 'SlotNeg', type => '%Slot', inputs => [ $b->as( $b->value( $v->inputs->[0] ), '%Slot' ) ]), $ty );
    }
    if (my $a = $ARITH{$op}) {
        if ($ty eq '%Slot') {
            return $b->emit(op => 'SlotArith', type => '%Slot', attr => { op => $a },
                inputs => [ map { $b->as($b->value($_), '%Slot') } $b->num_operands($v) ]);
        }
        # (an i64 op only where T1's intervals prove the result an IV, a
        # double op only on a number perl never reads as an integer: arith_type)
        my @in = map { $b->as($b->value($_), $ty) } $b->num_operands($v);
        return $b->emit(op => 'Arith', type => $ty, inputs => \@in, attr => { op => $a });
    }
    # PERL'S NUMERIC COMPARISONS (do_ncmp): two i64s as integers; i64s and
    # doubles as doubles (exact: a double is an integer to perl only below
    # 2**53, where an i64 converts exactly). What a %Slot or a %Str holds --
    # an IV, a UV, an NV, a string -- at run time, exactly: as doubles,
    # 9223372036854775807 == 9223372036854775806.
    if (my $c = $CMP{$op}) {
        my @in = map { $b->value($_) } $b->num_operands($v);
        return $b->emit(op => 'SlotNumCmp', type => 'i1', inputs => [ map { $b->as($_, '%Slot') } @in ], attr => { op => $c })
            if grep { $_->type =~ /\A%(?:Slot|Str)\z/ } @in;
        my $t = ( grep { $_->type ne 'i64' } @in ) ? 'double' : 'i64';
        return $b->emit(op => 'Cmp', type => 'i1', inputs => [ map { $b->as($_, $t) } @in ], attr => { op => $c });
    }
    # <=>: -1, 0 or 1, as (x > y) - (x < y); undef where neither is <, > or
    # == (a NaN: `ne` alone holds), a %Slot's answer only -- undef as a number
    # is the 0 the difference gives. Audit 6, U19.
    if ($op eq 'NumCmp') {
        my @in = map { $b->value($_) } $b->num_operands($v);
        my $slots = grep { $_->type =~ /\A%(?:Slot|Str)\z/ } @in;
        my $t = $slots ? '%Slot' : ( grep { $_->type ne 'i64' } @in ) ? 'double' : 'i64';
        my ($gt, $lt, $ne) = map { my $c = $_;
            $b->as($b->emit(op => $slots ? 'SlotNumCmp' : 'Cmp', type => 'i1', inputs => [ map { $b->as($_, $t) } @in ], attr => { op => $c }), 'i64') } qw(gt lt ne);
        my $d = $b->emit(op => 'Arith', type => 'i64', inputs => [ $gt, $lt ], attr => { op => 'sub' });
        return $b->as($d, $ty) unless $t ne 'i64' && $ty =~ /\A%(?:Slot|Str)\z/ && $v->may_be_undef;
        my $one = $b->emit(op => 'Const', type => 'i64', attr => { value => 1 });
        my $nan = $b->emit(op => 'Cmp', type => 'i1', attr => { op => 'eq' },
            inputs => [ $b->emit(op => 'Arith', type => 'i64', inputs => [ $b->emit(op => 'Arith', type => 'i64', inputs => [ $ne, $gt ], attr => { op => 'sub' }), $lt ], attr => { op => 'sub' }), $one ]);
        return $b->as($b->emit(op => 'Select', type => '%Slot', inputs => [ $nan, $b->emit(op => 'Undef', type => '%Slot'), $b->as($d, '%Slot') ]), $ty);
    }
    # PERL'S STRING COMPARISONS: bytewise, a shorter prefix first (cmp's
    # -1, 0 or 1; the others it against 0).
    if ($op eq 'StrCmp' || $SCMP{$op}) {
        my $c3 = $b->of_strings( 'StrCmp', 'i64', $v );
        return $b->as($c3, $ty) if $op eq 'StrCmp';
        my $z = $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
        return $b->as($b->emit(op => 'Cmp', type => 'i1', inputs => [ $c3, $z ], attr => { op => $SCMP{$op} }), $ty);
    }
    if ($op eq 'Concat') {
        return $b->as( $b->of_strings( 'Concat', '%Str', $v ), $ty );
    }
    # $ENV{KEY}: %ENV's metaobject's FETCH (Chalk::Impl::ENV).
    if ($op eq 'EnvRead') {
        my $k = $v->key // out('an EnvRead with no key');
        # (perl's %ENV read does not die: the wire gives it no exceptional edge)
        return $b->impl_call_no_die( '%ENV', 'FETCH', $b->as( $b->const_str($k), '%Slot' ) );
    }
    if ($op eq 'DefinedOr' || $op eq 'TernaryExpr' || $op eq 'And' || $op eq 'Or') {
        # A MERGE: its condition, an arm built in each block, a phi at the join.
        my ($cond, $then, $else);
        if ($op eq 'And' || $op eq 'Or') {
            # (OF A LIST -- `@x && sort ...` in list context -- the value is the
            # list or the left side's count, not one scalar: refused)
            out('an && or || of a list') if grep { _is_list($_) || $b->type_of($_) eq '%Array*' } grep { blessed($_) } $v->inputs->@[0, 1];
            # perl's && and ||: the left side's value when it decides, else
            # the right side's (built only then).
            my $lhs = $b->value($v->inputs->[0]);
            $cond = $b->truth($lhs);
            ($then, $else) = $op eq 'And' ? ( $v->inputs->[1], $lhs ) : ( $lhs, $v->inputs->[1] );
        }
        elsif ($op eq 'TernaryExpr') {
            ($cond, $then, $else) = $v->inputs->@*;
            $cond = $b->truth($b->value($cond));
        }
        else {
            my $lhs = $b->value($v->inputs->[0]);
            $cond = $b->emit(op => 'Defined', type => 'i1', inputs => [ $b->as( $lhs, '%Slot' ) ]);
            ($then, $else) = ($lhs, $v->inputs->[1]);
        }
        my $from = $b->{fn}{cur};
        # A VALUE MADE IN AN ARM IS THE ARM'S: it does not dominate the join, so
        # it is not seen after it (each arm gets the memo as it was before).
        my $tb = $b->new_block('then');
        my ($tv, $ev);
        { local $b->{fn}{memo} = { $b->{fn}{memo}->%* };
          local $b->{fn}{rx_ok} = $v->operation eq 'TernaryExpr' ? _rx_arm( $b->{fn}{rx_ok}, $v->inputs->[0], 0 ) : $b->{fn}{rx_ok};
          $tv = $b->as( blessed($then) && $then->isa('Chalk::Target::LLVM::Node') ? $then : $b->value($then), $ty ); }
        my $tend = $b->{fn}{cur};
        my $eb = $b->new_block('else');
        { local $b->{fn}{memo} = { $b->{fn}{memo}->%* };
          $ev = $b->as( blessed($else) && $else->isa('Chalk::Target::LLVM::Node') ? $else : $b->value($else), $ty ); }
        my $eend = $b->{fn}{cur};
        my $jb = $b->new_block('join');
        $from->{term} = [ 'condbr', $cond, $tb, $eb ];
        $tend->{term} = [ 'br', $jb ];
        $eend->{term} = [ 'br', $jb ];
        return $b->emit(op => 'Phi', type => $ty, inputs => [ $tv, $ev ], attr => { from => [ $tend, $eend ] });
    }
    if ($op eq 'Power') {
        return $b->as( $b->emit(op => 'Pow', type => '%Slot', inputs => [ map { $b->as( $b->value($_), '%Slot' ) } $v->inputs->@[0, 1] ]), $ty );
    }
    if ($op eq 'Repeat') {
        my ($l, $n) = $v->inputs->@[0, 1];
        my $k = $b->as( $b->value($n), 'i64' );
        # (B::SoN coerces the list to a Str there: the list repeated is the list)
        $l = $l->inputs->[0] while $ty eq '%Array*' && blessed($l) && $l->operation eq 'Coerce' && blessed( $l->inputs->[0] ) && _is_list( $l->inputs->[0] );
        return $b->emit(op => 'ARepeat', type => '%Array*', inputs => [ $b->array_of($l), $k ]) if $ty eq '%Array*';
        out('a Repeat of a list in scalar context') if _is_list($l);
        return $b->as( $b->emit(op => 'Repeat', type => '%Str', inputs => [ $b->ustr($l), $k ]), $ty );
    }
    return $b->bitwise($v) if $op =~ /\A(?:BitAnd|BitOr|BitXor|Complement|LeftShift|RightShift)\z/;
    # chomp's (or chop's) string of a value, and how many it took off. chomp
    # takes $/ off (the runtime's, Chalk::Impl::INPUT_RECORD_SEPARATOR's) --
    # but B::SoN's chomp is a value with no memory: made where it is used, it
    # may be made past a store to $/, so a program that writes $/ has none.
    # Of a string past ASCII, chop's last character is not its last byte.
    if ($op eq 'Chomp' || $op eq 'ChompValue') {
        my $kind = $v->can('kind') ? $v->kind // 'chomp' : 'chomp';
        out("a $kind of a list") if _is_list( $v->inputs->[0] );
        out('a chomp in a program that writes $/') if $kind eq 'chomp' && grep { $_->operation =~ /\A(?:EntryWrite|LocalAlias)\z/
            && grep { blessed($_) && $_->can('symbol') && ( $_->symbol // '' ) eq '/' } ( $_, $_->inputs->@* ) } _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});

        out("a $kind T2 does not have") unless $kind =~ /\A(?:chomp|chop)\z/;
        my $s = $b->as( $b->value( $v->inputs->[0] ), '%Str' );
        $s = $b->ascii_str( $s, 'a chop' ) if $kind eq 'chop';
        # chop's value is the character it took off; chomp's, how many
        return $b->as( $b->emit(op => 'ChopChar', type => '%Str', inputs => [$s]), $ty ) if $op eq 'ChompValue' && $kind eq 'chop';
        return $b->as( $b->emit(op => $op eq 'Chomp' ? 'Chomp' : 'ChompN', type => $op eq 'Chomp' ? '%Str' : 'i64', inputs => [$s], attr => { chop => $kind eq 'chop' }), $ty );
    }
    # `$o isa C`: through the run-time MOP's @ISA.
    if ($op eq 'IsaOp') {
        my ($o, $c) = $v->inputs->@[0, 1];
        # INHERITANCE `use parent` / `use base` SETS UP is in a use the loader
        # drops: the run-time MOP has no such parent ("n" for perl's "y").
        out('an isa in a program that uses parent or base (inheritance the loader drops)')
            if $Chalk::IR::Loader::USED_MODULES{parent} || $Chalk::IR::Loader::USED_MODULES{base};
        # (perl calls a class's own isa method for its answer)
        my $own_isa = 'an isa in a program where a class has an isa method of its own';
        out($own_isa) if grep { $_->name eq 'isa' } map { ( $_->subs, $_->methods ) } ( $b->{mop} ? $b->{mop}->classes : () );
        out($own_isa) if grep { /::isa\z/ } keys $b->glob_code_writes->%*;
        return $b->as( $b->emit(op => 'IsaOp', type => 'i1', inputs => [ $b->as( $b->value($o), '%Slot' ), $b->as( $b->value($c), '%Str' ) ]), $ty );
    }
    # `A xor B`: their truths differ.
    if ($op eq 'Xor') {
        my ($x, $y) = map { $b->truth( $b->value($_) ) } $v->inputs->@[0, 1];
        return $b->as( $b->emit(op => 'Cmp', type => 'i1', inputs => [ $x, $y ], attr => { op => 'ne' }), $ty );
    }
    if ($op eq 'Call' && $v->does_handle_io) {
        return $b->as( $b->io_value($v), $ty );
    }
    # A REGEX MATCH OF A CONSTANT PATTERN is a call of its own graph
    # (Chalk::Regex::Graph): [start, end, groups...] or undef; it is true when
    # that is defined. A capture reads the offsets of the match it names.
    if ($op eq 'RegexSubst' || $op eq 'Transliterate') {
        # IN PLACE (pinned, of a `my` scalar): how many it replaced. Else --
        # /r, floating, or of a value B::SoN folded a copy into -- the new string.
        return $b->as( $v->is_in_place ? $b->regex_subst_count($v) : $b->regex_subst_part( $v, 0 ), $ty );
    }
    return $b->as( $b->regex_subst_count( $v->inputs->[0] ), $ty ) if $op eq 'RegexSubstCount' || $op eq 'TransliterateCount';
    # pos($s): its cell (undef where no m//g left it)
    return $b->as( $b->emit(op => 'Load', type => '%Slot', inputs => [ ( $b->pos_cells( $v->inputs->[0] ) )[0] ]), $ty )
        if $op eq 'Call' && $v->gives_match_offset;
    return $b->array_of($v) if ( $op eq 'RegexMatch' || $op eq 'Match' ) && _is_list($v);
    return $b->as( $b->match_truth($v), $ty ) if $op eq 'RegexMatch' || $op eq 'Match';
    return $b->regex_capture($v) if $op eq 'RegexCapture';
    # A REGEX MATCH, literal or a qr value: no engine in T2 yet (the fallback has one).
    out('a regex match: T2 has no regex engine yet') if $op =~ /\A(?:RegexMatch|Match|RegexSubst|Subst|QrConst|Split)\z/;
    out($op . ( $op eq 'Call' ? ' ' . ( $v->dispatch_kind // '' ) . ' ' . ( $v->name // '' ) : '' ));
}

# -d PATH: a directory (1), something else there (''), nothing (undef).
# -e PATH: something there (1), nothing (undef). chdir PATH: 1, or '' where
# it could not. A require of a file B::SoN followed is done -- its subs are
# compiled in (1); of any other, not T2's.
sub path_value ($b, $v, $ty) {
    my @a = grep { blessed($_) } $v->inputs->@*;
    out( 'a ' . $v->name . ' of no argument' ) unless @a;
    if ( $v->loads_a_file ) {
        my $f = $a[0];
        out('a require of a file named at run time') unless $f->operation eq 'Constant' && defined $f->value;
        ( my $mod = $f->value ) =~ s{\.pm\z}{}; $mod =~ s{/}{::}g;
        # A BUILT-IN (strict, warnings) loads no file; a module B::SoN followed
        # is compiled in. Either is entered in the registry where the program
        # reads %INC.
        out( 'a require of ' . $f->value . ', not compiled in' )
            unless Chalk::Impl::is_built_in( $f->value )
                || $Chalk::IR::Loader::FOLLOWED{ $f->value } || $Chalk::IR::Loader::FOLLOWED{$mod};
        $b->impl_call( '%INC', 'enter', $b->as( $b->const_str( Chalk::Impl::inc_key( $f->value ) ), '%Slot' ) )
            if $b->special_containers->{'%INC'};
        return $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => 1 }), $ty );
    }
    my $op = $PATH_NODE{ $v->builtin_kind };
    return $b->as( $b->emit(op => $op, type => '%Slot', inputs => [ $b->as( $b->value( $a[0] ), '%Str' ) ]), $ty );
}

# int(X): X's integer (pp_int: an IV or a UV while one holds it). rand(X):
# a number in [0, X), X 1 when absent or 0 (perl's), from libc's generator --
# not perl's. abs(X): pp_abs's. hex(X), oct(X): pp_oct's, a UV past IV_MAX.
sub number_value ($b, $v, $ty) {
    my $name = $v->name;
    my @a = grep { blessed($_) } $v->inputs->@*;
    out("a $name of no argument (of \$_)") if $v->defaults_to_topic && !@a;
    my $node = $NUMBER_NODE{ $v->number_kind };
    if ( $node eq 'HexOct' ) {
        my $s = $b->as( $b->value( $a[0] ), '%Str' );
        $s = $b->ascii_str( $s, "a $name" );
        return $b->as( $b->emit(op => 'HexOct', type => '%Slot', inputs => [$s],
            attr => { oct => $v->numeral_base == 8, warn => $Chalk::IR::Loader::USED_MODULES{warnings} ? 1 : 0 }), $ty );
    }
    my $x = @a ? $b->as( $b->value( $a[0] ), '%Slot' ) : $b->emit(op => 'Undef', type => '%Slot');
    return $b->as( $b->emit(op => $node, type => '%Slot', inputs => [$x]), $ty );
}

# substr($s, $off, $len) READ (not an lvalue: B::SoN pins a store): from
# either end, the rest or a length (negative leaves that many off the end);
# undef outside the string, as perl's (see below). index($s, $t, $pos): -1 for none.
sub substr_value ($b, $v, $ty) {
    my @a = grep { blessed($_) } $v->inputs->@*;
    return $b->{fn}{memo}{ refaddr($v) } // out('a four-argument substr read before it is made') if $v->builtin_kind eq 'piece' && @a == 4;
    out('a ' . $v->name . ' of more than three arguments') if @a > 3;
    my $str = $b->ustr( $a[0] );
    if ($v->builtin_kind eq 'piece') {
        out('a substr of fewer than two arguments') if @a < 2;
        my $off = $b->as( $b->value( $a[1] ), 'i64' );
        my ( $len, $has ) = @a > 2
            ? ( $b->as( $b->value( $a[2] ), 'i64' ), $b->emit(op => 'Const', type => 'i1', attr => { value => 1 }) )
            : ( $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }), $b->emit(op => 'Const', type => 'i1', attr => { value => 0 }) );
        # OUTSIDE THE STRING it is undef -- and perl warns of it where its
        # warnings may be on, which chalk raises none of: stopped there.
        my $stop = $b->emit(op => 'Const', type => 'i1',
            attr => { value => $b->warnings_may_be_on ? 1 : 0 });
        return $b->emit(op => 'Substr', type => '%Slot', inputs => [ $str, $off, $len, $has, $stop ]);
    }
    out('an index of fewer than two arguments') if @a < 2;
    my $pos = @a > 2 ? $b->as( $b->value( $a[2] ), 'i64' ) : $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
    return $b->emit(op => 'Index', type => 'i64', inputs => [ $str, $b->ustr( $a[1] ), $pos ]);
}

# special_scalar($EntryDef) -> perl's special scalar of the run, read (a
# %Slot): $^W the warnings switch B::SoN's dowarn gives (-w); $^O the name of
# the operating system -- T2's target is the system it compiles on, so the
# compiling perl's; $^T the time the program started, kept at its start
# (special_startup); $^ "STDOUT_TOP", the top-of-page format name of STDOUT --
# in a program that selects no other handle. A write to one is refused at the
# write (walk).
sub special_scalar ($b, $v) {
    my $k = $v->special_scalar;
    if ($k eq 'warnings_switch') {
        my $on = ( $Chalk::IR::Loader::DOWARN // {} )->{on} ? 1 : 0;
        return $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => $on }), '%Slot' );
    }
    return $b->as( $b->const_str($^O), '%Slot' ) if $k eq 'os_name';
    return $b->emit(op => 'GLoad', type => '%Slot', attr => { global => $b->global_named("perl's start time") }) if $k eq 'start_time';
    if ($k eq 'format_top_name') {
        out('$^ where the program selects another handle (its top-of-page format name is that handle\'s)') if $b->selects;
        return $b->as( $b->const_str('STDOUT_TOP'), '%Slot' );
    }
    out("perl's special scalar $k");
}

# const_ref($Constant) -> `\1`, `\"a"`: a reference (tag 9) to a cell of its
# own holding the constant. What it holds is read-only in perl -- a write
# through it dies -- and B::SoN gives the referent's value but not its type
# (`\2` and `\"2"` alike): a program that dereferences a scalar anywhere is
# refused, so neither is ever read. Its type, its truth, its definedness and
# what it is as a reference are perl's.
sub const_ref ($b, $v) {
    out('a reference to a constant where the program dereferences a scalar (a write through it dies; its referent\'s type is not given)')
        if grep { $_->operation eq 'PostfixDeref' && ( $_->sigil // '' ) eq '$' } _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
    my $d = $v->value;
    my $x = !defined $d ? $b->emit(op => 'Undef', type => '%Slot')
          : $d =~ /\A-?[0-9]{1,18}\z/ ? $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => $d }), '%Slot' )
          : $b->as( $b->const_str($d), '%Slot' );
    my $c = $b->emit(op => 'HeapCell', type => '%Slot*', attr => { name => 'const_ref' });
    $b->emit(op => 'Store', type => 'void', inputs => [ $x, $c ]);
    return $b->emit(op => 'SRef', type => '%Slot', inputs => [$c]);
}

# _glob_name($n) -> the qualified name of the glob a constant `*name` is
# (B::SoN leaves main's unqualified), or undef for what is no glob.
sub _glob_name ($n) {
    return undef unless blessed($n) && $n->operation eq 'Constant' && ( $n->const_type // '' ) eq 'glob' && defined $n->value;
    return $n->value =~ /::/ ? $n->value : 'main::' . $n->value;
}

# _glob_of($n) -> the glob's name where $n is a reference to a glob (`\*name`).
sub _glob_of ($n) {
    return undef unless blessed($n) && $n->operation eq 'Ref';
    return _glob_name( $n->inputs->[0] );
}

# warn LIST: its message (the list joined) handed to its __WARN__ handler, else
# to STDERR -- t2_warn asks %SIG (the handler table) -- and true. Where it
# runs is its place on the control chain; one B::SoN puts on none runs
# nowhere it says: refused. A message not ending in a newline gets " at FILE
# line N.\n", the site B::SoN gives the warn (as a die's).
sub warn_value ($b, $v, $ty) {
    out('a warn B::SoN places on no control chain (when it runs is not known)')
        unless $v->can('control_in') && blessed( $v->control_in );
    out('a warn B::SoN gives no file and line (perl names them where its message does not end in a newline)')
        unless defined $v->line;
    my @a = grep { blessed($_) } $v->inputs->@*;
    out('a warn of nothing (perl warns of $@, or that something is wrong)') unless @a;
    my $arr = $b->emit(op => 'NewArray', type => '%Array*');
    for my $e (@a) {
        if (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $arr, $b->array_of($e) ]) }
        else { $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $b->as( $b->value($e), '%Slot' ) ]) }
    }
    my $m = $b->emit(op => 'Join', type => '%Str', inputs => [ $b->const_str(''), $arr ]);
    my $at = $b->const_str( ' at ' . ( $v->file // '-' ) . ' line ' . $v->line . ".\n" );
    return $b->as( $b->emit_call(op => 'Warn', type => '%Slot', inputs => [ $m, $at ]), $ty );
}

# builtin_value($Call, $ty) -> a builtin of one value (the scalar family),
# by what it does (builtin_kind): a character's (chr), a code point (ord),
# the time, a string reversed (reverse in scalar context), sprintf's,
# formline's, a prototype, a packed string, lock's operand.
sub builtin_value ($b, $v, $ty) {
    my $name = $v->name;
    my $kind = $v->builtin_kind // '';
    my @a = grep { blessed($_) } $v->inputs->@*;
    return $b->as( $b->emit(op => 'Time', type => 'i64'), $ty ) if $kind eq 'epoch_seconds';
    if ($kind eq 'reversed') {
        # IN SCALAR CONTEXT (a list's is an array): its list joined, its characters last first.
        out('a reverse of $_') unless @a;
        my $arr = $b->emit(op => 'NewArray', type => '%Array*');
        for my $e (@a) {
            if (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $arr, $b->array_of($e) ]) }
            else { $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $b->as( $b->value($e), '%Slot' ) ]) }
        }
        my $s = $b->emit(op => 'JoinS', type => '%Slot', inputs => [ $b->as( $b->const_str(''), '%Slot' ), $arr ]);
        return $b->as( $b->emit(op => 'StrRev', type => '%Slot', inputs => [$s]), $ty );
    }
    return $b->sprintf_value($v, $ty, @a) if $kind eq 'formatted';
    return $b->format_write($v, $ty, @a) if $kind eq 'format_line';
    if ($kind eq 'prototype_of') {
        # prototype(\&f) OF A SUB NAMED HERE: its prototype as B::SoN gave it, undef for none.
        my $r = $a[0];
        my $c = blessed($r) && $r->operation eq 'Ref' ? $r->inputs->[0] : undef;
        out('a prototype of other than \&name') unless @a == 1 && blessed($c) && $c->operation eq 'Constant' && ( $c->const_type // '' ) eq 'code';
        out('a prototype of a sub the program does not define') unless exists $Chalk::IR::Loader::PROTOTYPES{ $c->value // '' };
        my $p = $Chalk::IR::Loader::PROTOTYPES{ $c->value };
        return $b->as( defined $p ? $b->as( $b->const_str($p), '%Slot' ) : $b->emit(op => 'Undef', type => '%Slot'), $ty );
    }
    if ($kind eq 'packed') {
        # pack of C (a byte each), or of one Q or d>: each value's byte, wrapped as pack wraps it.
        my ($t, @vals) = @a;
        out('a pack of a template made at run time') unless blessed($t) && $t->operation eq 'Constant' && defined $t->value;
        out('a pack of a list') if grep { _is_list($_) } @vals;
        return $b->as( $b->emit(op => 'PackQ', type => '%Str', inputs => [ $b->as( $b->value( $vals[0] ), '%Slot' ) ]), $ty ) if $t->value eq 'Q' && @vals == 1;
        return $b->as( $b->emit(op => 'PackDouble', type => '%Str', inputs => [ $b->as( $b->value( $vals[0] ), 'double' ) ]), $ty ) if $t->value eq 'd>' && @vals == 1;
        my $want = 0;
        for my $item ( $t->value =~ /\G\s*(C(?:\d+|\*)?)/gc ) {
            my ($k) = $item =~ /C(.*)/;
            $want = $k eq '*' ? scalar @vals : $want + ( length $k ? $k : 1 );
        }
        out('a pack template other than C') unless $t->value =~ /\A(?:\s*C(?:\d+|\*)?)+\s*\z/;
        out('a pack of other than one value a byte') unless $want == @vals;
        out('a pack where a string goes past ASCII') if $b->past_ascii;
        my $r = $b->const_str('');
        $r = $b->emit(op => 'Concat', type => '%Str', inputs => [ $r, $b->emit(op => 'PackC', type => '%Str', inputs => [ $b->as( $b->value($_), '%Slot' ) ]) ]) for @vals;
        return $b->as( $r, $ty );
    }
    out("a $name of other than one argument (of \$_)") unless @a == 1;
    out("a $name of a list") if _is_list( $a[0] );
    # lock: perl's without threads is a no-op, its value its argument.
    return $b->as( $b->value( $a[0] ), $ty ) if $v->does_nothing_unthreaded;
    # (chr past 0xFF is a character string)
    return $b->as( $b->emit(op => 'Chr', type => '%Slot', inputs => [ $b->as( $b->value( $a[0] ), '%Slot' ) ]), $ty ) if $kind eq 'character';
    return $b->as( $b->emit(op => 'Ord', type => 'i64', inputs => [ $b->ustr( $a[0] ) ]), $ty );
}

# BITWISE OPS (pp_bit_and & co.). bitwise($op) -> its %Slot. Perl does & | ^
# ~ on two strings' bytes where no operand holds a number, on numbers
# otherwise (and under feature "bitwise" as the op says: its flavor). An
# operand T2 holds as a number decides it here; else at run time, by what
# the operands hold -- outside a loop or an arm. A result past what an i64
# holds (a UV) stops, unless only another bitwise op reads it.
#
# A NUMERIC READ OF A STRING LEAVES IT A NUMBER to the op after (perl caches
# the number): an operand read by bitwise ops alone (a shift's too) carries
# what those before did -- an i1, the string made a number (bit_numified) --
# and an op over one so made is on numbers. Sound where each reader is
# pinned: B::SoN pins a bitwise op on what may be a string only where each
# operand is one variable, assigned once (a node a copy or a second `my`
# shares stands for two: its op floats, and is refused here). Anything else
# reading the operand as a number is refused.
my %BITOP = (BitAnd => 0, BitOr => 1, BitXor => 2, Complement => 3);
sub bitwise ($b, $v) {
    my $op = $v->operation;
    my @in = $op eq 'Complement' ? ( $v->inputs->[0] ) : $v->inputs->@[0, 1];
    # (B::SoN's numeric reading of an operand is not perl's: the value is)
    my @leaf = map { _bit_leaf($_) } @in;
    my $inner = _bit_inner($v);
    my @x = map { $b->as( $b->value($_), '%Slot' ) } @leaf;
    # (the operands that may be strings another bitwise op also reads)
    my @shared = grep { $b->type_of( $leaf[$_] ) =~ /\A%(?:Slot|Str)\z/ && $b->_bit_readers( $leaf[$_] ) > 1 } 0 .. $#leaf;
    if ($op =~ /Shift\z/) {
        my $r = $b->emit(op => 'Shift', type => '%Slot', inputs => \@x, attr => { left => $op eq 'LeftShift', inner => $inner, integer => $v->integer });
        $b->bit_numified( $v, $leaf[$_], $x[$_], $b->emit(op => 'Const', type => 'i1', attr => { value => 1 }) ) for @shared;
        return $r;
    }
    my $flavor = $v->can('flavor') ? $v->flavor // '' : '';
    my $mode = $flavor eq 'numeric' ? 1 : $flavor eq 'string' ? 2
             : ( grep { $b->type_of($_) !~ /\A%(?:Slot|Str)\z/ } @leaf ) ? 1 : 0;
    if ($mode == 0) {
        out('a bitwise op on what may be strings, in a loop or an arm') if $b->{fn}{depth};
        out('a bitwise op on what may be a string read elsewhere (perl reads it as a number after a numeric read)')
            if grep { $b->_bit_readers($_) < 1 || $b->_bit_source_numified($_) } @leaf;
    }
    push @x, $b->emit(op => 'Undef', type => '%Slot') if @x == 1;
    # (one an op before made a number: on numbers, whatever its tag says)
    my %flag = $mode == 0 ? map { my $f = $b->bit_flag( $v, $leaf[$_] ); defined $f ? ( $_ => $f ) : () } @shared : ();
    my @f = map { $flag{$_} // $b->emit(op => 'Const', type => 'i1', attr => { value => 0 }) } 0, 1;
    my $r = %flag
        ? $b->emit(op => 'BitOpMade', type => '%Slot', inputs => [ @x, @f ], attr => { op => $BITOP{$op}, inner => $inner })
        : $b->emit(op => 'BitOp', type => '%Slot', inputs => \@x, attr => { op => $BITOP{$op}, mode => $mode, inner => $inner });
    if (@shared && $mode != 2) {
        my $num = $mode == 1 ? $b->emit(op => 'Const', type => 'i1', attr => { value => 1 })
                             : $b->emit(op => 'BitNumeric', type => 'i1', inputs => [ @x, @f ], attr => { op => $BITOP{$op} });
        $b->bit_numified( $v, $leaf[$_], $x[$_], $num ) for @shared;
    }
    # (under `use integer` a number is signed; its operands' bits are the same)
    return $v->integer ? $b->emit(op => 'BitSigned', type => '%Slot', inputs => [$r]) : $r;
}

# bit_flag($op, $leaf) -> the i1 that says an earlier bitwise op made $leaf (a
# string) a number, where bitwise op $op reads it; undef where none has. Each
# reader of $leaf must be pinned (made in the order perl runs them), and none
# before made where its i1 is not seen here (a loop, an arm, an eval).
sub bit_flag ($b, $v, $leaf) {
    out('a bitwise op on what may be a string another bitwise op reads, not both pinned where perl runs them')
        if grep { !( $_->can('control_in') && blessed( $_->control_in ) ) } $b->_bit_ops_of($leaf);
    my $f = $b->{fn}{bitflag}{ refaddr($leaf) };
    out('a bitwise op on what may be a string an op in a loop, an arm or an eval read as a number') if defined $f && !ref $f;
    return $f;
}

# bit_numified($op, $leaf, $x, $num): bitwise op $op, done on numbers where
# i1 $num, made $leaf (its value $x) a number if it was a string.
sub bit_numified ($b, $v, $leaf, $x, $num) {
    my $k = refaddr($leaf);
    return if defined $b->{fn}{bitflag}{$k} && !ref $b->{fn}{bitflag}{$k};
    # (where its i1 would not be seen after: lost)
    if ( $b->{fn}{depth} || ( $b->{fn}{evals} // [] )->@* ) { $b->{fn}{bitflag}{$k} = 'lost'; return }
    my $was = $b->{fn}{bitflag}{$k} // $b->emit(op => 'Const', type => 'i1', attr => { value => 0 });
    $b->{fn}{bitflag}{$k} = $b->emit(op => 'BitNumified', type => 'i1', inputs => [ $was, $num, $x ]);
}

# _value_users($n) -> the nodes that take $n's value (not as their memory).
sub _value_users ($n) {
    my %seen;
    return grep {
        my $u = $_;
        grep { refaddr($_) == refaddr($n) } _values_in($u)
    } grep { blessed($_) && !$seen{ refaddr($_) }++ } ( $n->consumers // [] )->@*;
}

# _values_in($n) -> its inputs that are values: not the control a branch, a
# merge or a way out takes.
sub _values_in ($n) {
    my $op = $n->operation;
    return () if $op =~ /\A(?:Region|Loop|Proj|Exc)\z/;
    return grep { blessed($_) } $op eq 'If' ? $n->inputs->@[ 1 .. $n->inputs->$#* ] : $n->inputs->@*;
}

# _bit_leaf($n) -> $n under B::SoN's numeric Coerces of a bitwise operand.
sub _bit_leaf ($n) {
    $n = $n->inputs->[0] while blessed($n) && $n->operation eq 'Coerce' && $n->stamp_is(qw(Int Num)) && blessed( $n->inputs->[0] );   # static type
    return $n;
}

# _bit_inner($op) -> only other bitwise ops read its value.
sub _bit_inner ($n) {
    my @u = _value_users($n);
    my @other = grep { $_->operation !~ $BIT && !( $_->operation eq 'Coerce' && $_->stamp_is(qw(Int Num)) && _bit_inner($_) ) } @u;   # static type
    return @u && !@other ? 1 : 0;
}

# _bit_readers($leaf) -> how many bitwise ops read it; -1 where something
# else reads it but as a string (print, a join, a concatenation).
sub _bit_readers ($b, $n) {
    my $k = 0;
    for my $u ($b->value_readers($n)) {
        my $o = $u->operation;
        if ($o =~ $BIT) { $k++; next }
        if ($o eq 'Coerce' && $u->stamp_is(qw(Int Num))) {   # static type
            my $r = $b->_bit_readers($u);
            return -1 if $r < 0;
            $k += $r;
            next;
        }
        next if $o eq 'Coerce' && $u->stamp_is('Str') && !grep { $_->operation !~ /\A(?:Print|Concat)\z/ } $b->value_readers($u);   # static type
        next if $o =~ /\A(?:Print|Concat)\z/;
        return -1;
    }
    return $k;
}

# _bit_source_numified($leaf) -> true where what $leaf holds is an %ENV value
# or an @ARGV element (itself, or through a `//`'s left side) that the
# program may read as a number elsewhere: perl's numeric read numifies the
# element itself, and a `//` copies it with its number. B::SoN makes one node
# of each `$ENV{K}`; an @ARGV element read counts for each it may be (the
# same index, or one not a constant).
sub _bit_source_numified ($b, $leaf) {
    my (@src, %chain);
    my @todo = ($leaf);
    while (defined( my $n = shift @todo )) {
        next if !blessed($n) || $chain{ refaddr($n) }++;
        if ( $n->operation eq 'DefinedOr' ) { push @todo, $n->inputs->[0]; next }
        if ( $n->operation eq 'Phi' )       { push @todo, $n->inputs->@*; next }
        push @src, $n if $n->operation eq 'EnvRead' || _argv_element($n);
    }
    return 0 unless @src;
    my @all = _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} );
    my @same = map {
        my $s = $_;
        $s->operation eq 'EnvRead' ? grep { $_->operation eq 'EnvRead' && $_->key eq $s->key } @all
                                   : grep { _argv_element($_) && _argv_may_be( $_, $s ) } @all
    } @src;
    # (what reads it as no number: a test of definedness, a print, a `.`, a
    # `//` whose value is read so too; the bitwise ops of $leaf itself)
    my %seen;
    my $numifies;
    $numifies = sub ($n) {
        return 0 if $seen{ refaddr($n) }++;
        for my $u ($b->value_readers($n)) {
            my $o = $u->operation;
            next if $o =~ /\A(?:Defined|Print|Concat)\z/;
            next if $o eq 'Coerce' && $u->stamp_is('Str') && !grep { $_->operation !~ /\A(?:Print|Concat)\z/ } $b->value_readers($u);   # static type
            next if refaddr($n) == refaddr($leaf) && ( $o =~ $BIT || $o eq 'Coerce' && $u->stamp_is(qw(Int Num)) && !grep { $_->operation !~ $BIT } $b->value_readers($u) );   # static type
            if ( $o eq 'Phi' || $o eq 'DefinedOr' && blessed( $u->inputs->[0] ) && refaddr( $u->inputs->[0] ) == refaddr($n) ) { return 1 if $numifies->($u); next }
            return 1;
        }
        return 0;
    };
    return scalar grep { $numifies->($_) } @same;
}

# _argv_element($n) -> an element of @ARGV read by index.
sub _argv_element ($n) {
    return blessed($n) && $n->operation eq 'Subscript' && blessed( $n->inputs->[0] ) && $n->inputs->[0]->is_argv;
}

# _argv_may_be($x, $y) -> @ARGV elements $x and $y may be one: their indices
# are not two different constants.
sub _argv_may_be ($x, $y) {
    my @i = map { my $i = $_->inputs->[1]; blessed($i) && $i->operation eq 'Constant' && defined $i->value && $i->value =~ /\A-?\d+\z/ ? $i->value : undef } $x, $y;
    return !( defined $i[0] && defined $i[1] && $i[0] != $i[1] );
}

# _bit_ops_of($leaf) -> the bitwise ops (a shift too) reading $leaf, directly
# or through B::SoN's numeric Coerce.
sub _bit_ops_of ($b, $n) {
    return map {
        $_->operation =~ $BIT ? ($_) : $b->_bit_ops_of($_)
    } grep { $_->operation =~ $BIT || $_->operation eq 'Coerce' && $_->stamp_is(qw(Int Num)) } $b->value_readers($n);   # static type
}

# value_readers($n) -> the nodes of the program that take $n's value (not as
# their memory), found by their inputs: a consumer list may miss a reader
# (a Coerce Analysis remade lists none -- `$ARGV[2] // 6` read by a bitwise
# op had no reader).
sub value_readers ($b, $n) {
    my $ix = $b->{value_readers} //= do {
        my (%ix, %seen);
        for my $u (grep { blessed($_) && !$seen{ refaddr($_) }++ } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} )) {
            my %k;
            $k{ refaddr($_) }++ for _values_in($u);
            push $ix{$_}->@*, $u for keys %k;
        }
        \%ix;
    };
    return ( $ix->{ refaddr($n) } // [] )->@*;
}

# format_write($Call, $ty, $picture, @values) -> a format's formline, in the
# sub `write` calls (B::SoN's __FORMAT__:main::STDOUT): its lines made and
# printed -- what write does with what formline accumulates. Each line its
# text and its @<<< / @>>> fields (one value each), its trailing spaces
# chopped, as formline's are. Another field kind, another handle, or a
# formline elsewhere is not T2's.
sub format_write ($b, $v, $ty, $pic, @vals) {
    out('a formline outside a format of STDOUT') unless ( $b->{fn}{format_of} // '' ) =~ /\A(?:main::)?STDOUT\z/;
    out('a format written in a program that selects a handle') if $b->selects;
    out('a formline of a picture made at run time') unless blessed($pic) && $pic->operation eq 'Constant' && defined $pic->value;
    out('a formline of a list') if grep { _is_list($_) } @vals;
    my @out;
    for my $line ( split /(?<=\n)/, $pic->value ) {
        my $nl = $line =~ s/\n\z// ? "\n" : '';
        my @parts;
        pos($line) = 0;
        while ( pos($line) < length $line ) {
            if ( $line =~ /\G([^\@^~]+)/gc ) { push @parts, $b->const_str($1); next }
            $line =~ /\G\@(<*|>*)(?![<>|#*])/gc or out('a format field T2 does not have (' . substr( $line, pos($line), 6 ) . ')');
            my $f = $1;
            out('a format with more fields than values') unless @vals;
            push @parts, $b->emit(op => 'FormField', type => '%Str', inputs => [ $b->as( $b->value( shift @vals ), '%Slot' ),
                $b->emit(op => 'Const', type => 'i64', attr => { value => 1 + length $f }) ], attr => { right => ( $f =~ /\A>/ ? 1 : 0 ) });
        }
        my $l = @parts ? shift @parts : $b->const_str('');
        $l = $b->emit(op => 'Concat', type => '%Str', inputs => [ $l, $_ ]) for @parts;
        $l = $b->emit(op => 'RTrim', type => '%Str', inputs => [$l]) if $nl;
        push @out, $l, ( length $nl ? $b->const_str($nl) : () );
    }
    $b->emit(op => 'Print', type => 'void', inputs => [$_], attr => { fd => 1 }) for @out;
    return $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => 1 }), $ty );
}

# print_to_handle($Print) -> it prints to an in-memory handle (a `my $fh`,
# or with none in a program that selects one): its value 1 or undef.
sub print_to_handle ($b, $p) {
    return 1 if !( $p->can('has_filehandle') && $p->has_filehandle ) && $b->selects;
    return 0 unless $p->can('has_filehandle') && $p->has_filehandle;
    my $fh = $p->inputs->[0];
    return blessed($fh) && $fh->operation eq 'LexicalAccess' ? 1 : 0;
}

# warnings_may_be_on -> true where perl's own may be on somewhere in the program (asked once).
sub warnings_may_be_on ($b) {
    return $b->{warnings_on} //= Chalk::Impl::warnings_may_be_on( _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) // 0;
}

# past_ascii -> a string constant of the program goes past ASCII, or it
# decodes UTF-8 (T2's strings are bytes; perl's past ASCII are characters,
# a decoded one's by Unicode's rules).
sub past_ascii ($b) {
    return $b->{past_ascii} //= scalar grep { $_->operation eq 'Constant' && ( $_->const_type // '' ) eq 'string' && ( $_->value // '' ) =~ /[^\x00-\x7f]/
                                              || $_->operation eq 'Call' && $_->decodes_utf8 }
        _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
}

# ascii_str($str, $what) -> $str, a %Str whose bytes $what takes for its
# characters: one past ASCII is a stop where it is met.
sub ascii_str ($b, $s, $what) {
    return $s unless $b->past_ascii;
    $b->emit(op => 'StopUnless', type => 'void', inputs => [ $b->emit(op => 'IsAscii', type => 'i1', inputs => [$s]),
        $b->const_str("$what of a string past ASCII: stopped (chalk, T2)\n") ]);
    return $s;
}

# sprintf_value($Call, $ty, $format, @args) -> sprintf of a constant format:
# its literal text kept, each conversion one snprintf (t2_fmt) of its
# argument -- a * width or precision the next argument, as perl's.
sub sprintf_value ($b, $v, $ty, $f, @args) {
    out('a sprintf of no format') unless blessed($f);
    out('a sprintf of a format made at run time') unless $f->operation eq 'Constant' && defined $f->value;
    my $fmt = $f->value;
    my @parts;
    # (of a list: how many it holds is known only as it runs, so each
    # conversion's is the next item of them all, undef past the last)
    my $all;
    if ( grep { _is_list($_) } @args ) {
        $all = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $all, $b->as_list($_) ]) for @args;
    }
    my $at = 0;
    my $next = sub () {
        return $b->emit(op => 'AGet', type => '%Slot', inputs => [ $all, $b->emit(op => 'Const', type => 'i64', attr => { value => $at++ }) ]) if $all;
        return @args ? $b->as( $b->value( shift @args ), '%Slot' ) : $b->emit(op => 'Undef', type => '%Slot');
    };
    pos($fmt) = 0;
    while (pos($fmt) < length $fmt) {
        if ($fmt =~ /\G([^%]+)/gc) { push @parts, $b->const_str($1); next }
        if ($fmt =~ /\G%%/gc) { push @parts, $b->const_str('%'); next }
        $fmt =~ /\G%([-+ 0#]*)(\*|\d*)(?:\.(\*|\d*))?([a-zA-Z])/gc
            or out('a sprintf conversion T2 does not read (' . substr($fmt, pos($fmt), 6) . ')');
        my ($flags, $w, $p, $c) = ($1, $2, $3, $4);
        my %kind = (d => 0, i => 0, u => 0, x => 0, X => 0, o => 0, e => 1, E => 1, f => 1, F => 1, g => 1, G => 1, s => 2, c => 3);
        out("a sprintf %$c") unless exists $kind{$c};
        my $wn = $w eq '*' ? $b->as( $next->(), 'i64' ) : $b->emit(op => 'Const', type => 'i64', attr => { value => length $w ? $w : 0 });
        my $pn = !defined $p ? $b->emit(op => 'Const', type => 'i64', attr => { value => -1 })
               : $p eq '*'   ? $b->as( $next->(), 'i64' )
               :               $b->emit(op => 'Const', type => 'i64', attr => { value => length $p ? $p : 0 });
        out('a sprintf %c of a precision') if $c eq 'c' && defined $p;
        # (perl's integers are 64 bits: C's with `l`; %i is %d)
        my $conv = $kind{$c} == 0 ? 'l' . ( $c eq 'i' ? 'd' : $c ) : $c;
        # perl pads %s and %c with zeros under 0 (C ignores the flag): made
        # unpadded, then zeros to the width. A * width may be negative (left
        # justified, spaces), so only a written width is lowered.
        my $zero = $kind{$c} >= 2 && $flags =~ /0/ && $flags !~ /-/;
        out("a sprintf %0*$c (a zero-padded width from the arguments)") if $zero && $w eq '*';
        $flags =~ tr/0//d if $zero;
        my $spec = '%' . $flags . '*' . ( $c eq 'c' ? '' : '.*' ) . $conv;
        my $kn = $b->emit(op => 'Const', type => 'i64', attr => { value => $kind{$c} });
        if ($zero) {
            my $x = $b->emit(op => 'Fmt', type => '%Str', inputs => [ $b->const_str($spec), $kn,
                $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }), $pn, $next->() ]);
            my $k = $b->emit(op => 'Arith', type => 'i64', attr => { op => 'sub' }, inputs => [ $wn, $b->emit(op => 'StrLen', type => 'i64', inputs => [$x]) ]);
            push @parts, $b->emit(op => 'Repeat', type => '%Str', inputs => [ $b->const_str('0'), $k ]), $x;
            next;
        }
        push @parts, $b->emit(op => 'Fmt', type => '%Str', inputs => [ $b->const_str($spec), $kn, $wn, $pn, $next->() ]);
    }
    my $r = @parts ? shift @parts : $b->const_str('');
    $r = $b->emit(op => 'Concat', type => '%Str', inputs => [ $r, $_ ]) for @parts;
    return $b->as( $r, $ty );
}

# printf_stmt($Call) -> a printf where it stands: sprintf's string of its
# format and arguments (sprintf_value: a format written out), printed to
# STDOUT, or to STDOUT or STDERR by name. Its value is 1, as print's.
# shortcut: the wire marks no handle on a printf (a Print has
# has_filehandle), so a first operand that is no string written out -- a
# handle in a variable, a format made at run time -- cannot be told apart
# and is refused; a bareword handle is a Glob constant, which no format is.
sub printf_stmt ($b, $s) {
    my @a = grep { blessed($_) } $s->inputs->@*;
    my $fd = 1;
    my $to;
    if ( @a && $a[0]->operation eq 'Constant' && ( $a[0]->const_type // '' ) eq 'glob' ) {
        my $name = ( shift(@a)->value // '' ) =~ s/\A(?:main)?:://r;
        $fd = { STDOUT => 1, STDERR => 2 }->{$name} // out('a printf to a filehandle other than STDOUT or STDERR');
    }
    elsif ( @a && ( $a[0]->operation eq 'PostfixDeref' && ( $a[0]->sigil // '' ) eq '*' || $b->opened_fh( $a[0] ) ) ) {
        $to = $b->fh_handle( shift @a );
    }
    elsif ( $b->selects ) { out('a printf to the handle a select chose') }
    out('a printf whose first operand is no format written out (a handle in a variable, or a format made at run time)')
        unless @a && $a[0]->operation eq 'Constant' && ( $a[0]->const_type // '' ) eq 'string' && defined $a[0]->value;
    my $str = $b->sprintf_value($s, '%Str', @a);
    if ($to) {
        my $ok = $b->emit(op => 'FhPrint', type => 'i1', inputs => [ $to, $str ]);
        $b->{fn}{memo}{ refaddr($s) } = $b->emit(op => 'Select', type => '%Slot', inputs => [ $ok, $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => 1 }), '%Slot' ), $b->emit(op => 'Undef', type => '%Slot') ]);
        return;
    }
    $b->emit(op => 'Print', type => 'void', inputs => [$str], attr => { fd => $fd });
    $b->{fn}{memo}{ refaddr($s) } = $b->emit(op => 'Const', type => 'i64', attr => { value => 1 });
    return;
}

# truth($node) -> an i1: perl's truth of a value of any slice type.
sub truth ($b, $n) {
    return $n if $n->type eq 'i1';
    $n = $b->as($n, 'i64') if $n->type eq '%Array*';
    return $b->emit(op => 'Truth', type => 'i1', inputs => [$n]);
}

# as($node, $type) -> the node converted to that type (itself if it is one).
sub as ($b, $n, $ty) {
    return $n if $n->type eq $ty;
    # AN ARRAY AS A SCALAR is its count (`if (@a)`, `@a + 3`). A list that is
    # no array -- a slice, a range, an unpack, a choice of lists -- is not:
    # perl's scalar of it is its last value, a flip-flop, its first, the
    # arm's own. Refused (a node's consumers need not list every use, so
    # list_only cannot be all of the guard).
    out('a list taken as a scalar (' . $n->op . ')')
        if $n->type eq '%Array*' && ( $n->op =~ /\A(?:ASlice|HSlice|LSlice|ARange|UnpackC|Glob)\z/ || $n->op eq 'Phi' && $n->attr->{list_choice} );
    $n = $b->emit(op => 'ALen', type => 'i64', inputs => [$n]) if $n->type eq '%Array*';
    return $n if $n->type eq $ty;
    # A STRING CONSTANT AS A SCALAR is one box the program holds (@s<id>.box):
    # nothing writes into a box, and one made at each use was most of what a
    # compiled T2 allocated.
    if ( $n->op eq 'ConstStr' && $ty eq '%Slot' ) {
        $b->{boxed}{ $n->attr->{value} } = 1;
        return $b->emit(op => 'ConstBox', type => '%Slot', attr => $n->attr);
    }
    out("a conversion " . $n->type . " -> $ty") unless exists $Chalk::Target::LLVM::Printer::CONVERT{ $n->type . '>' . $ty };
    return $b->emit(op => 'Convert', type => $ty, inputs => [$n], attr => { from => $n->type });
}

# bound_scalar($EntryDef) -> a package scalar some `local` of the program
# binds to a new scalar (B::SoN's EntryWrite `local`, design B section 4),
# or a glob bind (`*x = \EXPR`) to another: its name is a binding (bind::NAME,
# a reference to the scalar's cell, undef for its global), read through on each access. Any other is its global.
sub bound_scalar ($b, $n) {
    $b->{bound_scalars} //= { map { ( $b->global_of( $_->inputs->[0] ) => 1 ) }
        grep { $_->operation eq 'EntryWrite' && ( $_->binds || $_->can('local') && $_->local ) && blessed( $_->inputs->[0] ) && $_->inputs->[0]->is_package_scalar }
        _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ),
        map { $_->graph ? $_->graph->component : () } map { $_->methods } $b->{mop} ? $b->{mop}->classes : () };
    return blessed($n) && $n->is_package_scalar && !$b->is_topic($n) && $b->{bound_scalars}{ $b->global_of($n) } ? 1 : 0;
}
# literal_bound($EntryDef) -> a package scalar some glob bind gives a literal
# (`*x = \42`): perl's scalar is then read-only, and a store dies.
sub literal_bound ($b, $n) {
    $b->{literal_bound} //= { map { ( $b->global_of( $_->inputs->[0] ) => 1 ) }
        grep { $_->operation eq 'EntryWrite' && $_->binds && blessed( $_->inputs->[0] ) && $_->inputs->[0]->is_package_scalar
               && blessed( $_->inputs->[1] ) && $_->inputs->[1]->operation eq 'Constant' }
        _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ),
        map { $_->graph ? $_->graph->component : () } map { $_->methods } $b->{mop} ? $b->{mop}->classes : () };
    return $b->{literal_bound}{ $b->global_of($n) } ? 1 : 0;
}
# ro_literal_ref($bind, $Constant) -> a reference to a read-only cell holding
# the literal a glob bind gives a name, one per bind (the pool scalar_ref's
# literals use: t2_is_ro, so a store through it dies).
sub ro_literal_ref ($b, $s, $c) {
    my $k = $b->{ro_cells}{ refaddr($s) . ':' . refaddr($c) } //= $b->{ro_n}++;
    out('more than 253 references to literals') if $k >= 253;   # (the last three: perl's immortals, t2_ro_imm)
    my $d = $c->value;
    my $x = !defined $d ? $b->emit(op => 'Undef', type => '%Slot')
          : $d =~ /\A-?[0-9]{1,18}\z/ ? $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => $d }), '%Slot' )
          : $b->as( $b->const_str($d), '%Slot' );
    my $cell = $b->emit(op => 'ROCell', type => '%Slot*', attr => { index => $k });
    $b->emit(op => 'Store', type => 'void', inputs => [ $x, $cell ]);
    return $b->emit(op => 'SRef', type => '%Slot', inputs => [$cell]);
}
# mop_load($cell) / mop_store($cell, $value): a scalar container read and
# written through its metaobject (docs/plans/2026-12-16-variables-through-the-mop.md).
sub mop_load ($b, $cell) { return $b->emit(op => 'MopLoad', type => '%Slot', inputs => [$cell]) }
sub mop_store ($b, $cell, $v) { return $b->emit(op => 'MopStore', type => 'void', inputs => [ $cell, $v ]) }
# special_cell($EntryDef) -> the %Slot* of a special scalar ($$, $/), whose
# metaobject start-up makes its Impl object (special_startup); its reads and
# writes are that object's FETCH and STORE. A write may die; a read only where
# a program ties one.
sub special_cell ($b, $n) {
    return $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named( 'special::' . special_key($n) ) });
}
sub special_load ($b, $n) {
    my $load = $b->ties ? 'emit_call' : 'emit';
    return $b->$load( op => 'MopLoad', type => '%Slot', inputs => [ $b->special_cell($n) ] );
}
sub special_store ($b, $n, $v) { return $b->emit_call(op => 'MopStore', type => 'void', inputs => [ $b->special_cell($n), $v ]) }

# scalar_addr($EntryDef) -> the %Slot* of the scalar its name is bound to now.
sub scalar_addr ($b, $n) {
    my $static = $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_of($n) });
    return $static unless $b->bound_scalar($n);
    my $bind = $b->emit(op => 'GLoad', type => '%Slot', attr => { global => $b->global_named( 'bind::' . $n->qualified_name ) });
    return $b->emit(op => 'BindAddr', type => '%Slot*', inputs => [ $bind, $static ]);
}

1;
