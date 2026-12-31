# ABOUTME: Chalk::Target::LLVM::Lowering::*: one T1 node and its operands, already lowered, become a
# ABOUTME: Piece -- the LLVM nodes of its type -- and what stage 1 does not take is refused by name.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;
use Chalk::Target::LLVM::Node;
use Chalk::Target::LLVM::Lowering::Arithmetic;
use Chalk::Target::LLVM::Lowering::Comparisons;
use Chalk::Target::LLVM::Lowering::Constants;
use Chalk::Target::LLVM::Lowering::Convert;
use Chalk::Target::LLVM::Lowering::Logic;
use Chalk::Target::LLVM::Lowering::Print;
use Chalk::Target::LLVM::Lowering::Strings;
use Chalk::Target::LLVM::Lowering::Variables;

my $f = Chalk::IR::NodeFactory->new;
sub t2 ( $op, $type, %attr ) { Chalk::Target::LLVM::Node::_n( op => $op, type => $type, attr => \%attr ) }
sub ops ($piece) { [ map { $_->op } $piece->nodes->@* ] }
sub constant ( $type, $value, $stamp ) {
    my $n = $f->make( 'Constant', value => $value, const_type => $type );
    $n->set_stamp( Chalk::MOP::Type->named($stamp) );
    return $n;
}
sub of_two ( $op, %more ) { $f->make( $op, inputs => [ constant( 'integer', 7, 'Int' ), constant( 'integer', 2, 'Int' ) ], %more ) }

my ( $i7, $i2 ) = ( t2( 'Const', 'i64', value => 7 ), t2( 'Const', 'i64', value => 2 ) );
my $d     = t2( 'Const', 'double', value => 0.5 );
my $slot  = t2( 'Undef', '%Slot' );
my $str   = t2( 'ConstStr', '%Str', value => 'ab' );
my $REFUSED = 'T2: out of its slices \(';

subtest 'conversions' => sub {
    my $convert = Chalk::Target::LLVM::Lowering::Convert->new;
    is_deeply ops( $convert->as( $i7, 'i64' ) ), [], 'to its own type: nothing';
    is refaddr( $convert->as( $i7, 'i64' )->result ), refaddr($i7), '... and the value itself';
    my $boxed = $convert->as( $str, '%Slot' );
    is_deeply ops($boxed), ['ConstBox'], 'a string constant as a scalar is its one box';
    is_deeply [ $boxed->strings->[0]->@[ 2, 3 ] ], [ 'ab', true ], '... which is asked for';
    like dies { $convert->as( t2( 'NewArray', '%Array*' ), 'i64' ) }, qr/$REFUSED.*a conversion %Array\* -> i64/, 'an unknown one is refused';
};

subtest 'arithmetic' => sub {
    my $arith = Chalk::Target::LLVM::Lowering::Arithmetic->new;
    my $add   = of_two('Add');
    is_deeply ops( $arith->lower( $add, 'i64',    $i7, $i2 ) ), ['Arith'], 'two i64s: one add';
    is_deeply ops( $arith->lower( $add, 'double', $i7, $d ) ), [ 'Convert', 'Arith' ], 'a double: the i64 converted';
    is_deeply ops( $arith->lower( $add, '%Slot',  $i7, $i2 ) ), [ 'Convert', 'Convert', 'SlotArith' ], 'boxed, then added';
    my $div = $arith->lower( of_two('Divide'), 'double', $i7, $i2 );
    is_deeply ops($div), [ 'Convert', 'Convert', 'Div' ], 'a division of doubles';
    like $div->strings->[0][2], qr/\AIllegal division by zero at /, 'its message is asked for';
    is_deeply ops( $arith->lower( of_two('Divide'), '%Slot', $slot, $slot ) ), ['SlotDiv'], 'a division of scalars';
    my $mod = $arith->lower( of_two('Modulo'), 'i64', $i7, $i2 );
    is_deeply ops($mod), ['Mod'], 'a modulus of i64s';
    like $mod->strings->[0][2], qr/\AIllegal modulus zero at /, '... its message';
    is_deeply ops( $arith->lower( of_two('Modulo'), '%Slot', $slot, $slot ) ), ['SlotMod'], 'a modulus of scalars';
    my $neg = $f->make( 'Negate', inputs => [ constant( 'integer', 7, 'Int' ) ] );
    is_deeply ops( $arith->lower( $neg, 'i64',   $i7 ) ), [ 'Const', 'Arith' ], '-x of an i64: 0 - x';
    is_deeply ops( $arith->lower( $neg, '%Slot', $slot ) ), ['SlotNeg'], '-x of a scalar';
    like dies { $arith->lower( of_two('Divide'), 'i64', $i7, $i2 ) }, qr/$REFUSED.*Divide typed Int/, 'a division is never truncated';
    like dies { $arith->lower( of_two( 'Add', integer => 1 ), 'i64', $i7, $i2 ) }, qr/$REFUSED.*use integer/, '`use integer` refused by name';
    for my $case ( [ Num => 'Numify' ], [ Str => 'Stringify' ] ) {
        my $to = $f->make( 'Coerce', inputs => [ constant( 'string', 'x', 'Str' ) ], from_repr => 'Scalar', to_repr => $case->[0] );
        $to->set_stamp( Chalk::MOP::Type->named( $case->[0] ) );
        is_deeply ops( $arith->lower( $to, '%Slot', $slot ) ), [ $case->[1] ], "a scalar to a $case->[0]";
    }
    my $glob = $f->make( 'Coerce', inputs => [ constant( 'glob', 'main::x', 'Glob' ) ], from_repr => 'Glob', to_repr => 'Str' );
    like dies { $arith->lower( $glob, '%Str', $str ) }, qr/$REFUSED.*glob/, 'a coercion of a glob refused';
};

subtest 'comparisons' => sub {
    my $cmp    = Chalk::Target::LLVM::Lowering::Comparisons->new;
    my $num_lt = of_two('NumLt');
    is_deeply ops( $cmp->lower( $num_lt, 'i1', $i7, $i2 ) ), ['Cmp'], 'two i64s: one compare';
    is $cmp->lower( $num_lt, 'i1', $i7, $i2 )->result->type, 'i1', 'a comparison is an i1';
    is_deeply ops( $cmp->lower( $num_lt, 'i1', $i7, $d ) ), [ 'Convert', 'Cmp' ], 'an i64 and a double: as doubles';
    is_deeply ops( $cmp->lower( $num_lt, 'i1', $slot, $i2 ) ), [ 'Convert', 'SlotNumCmp' ], 'a scalar: by what it holds';
    is $cmp->lower( of_two('NumCmp'), 'i64',   $i7,   $i2 )->result->type, 'i64',  '<=> of i64s';
    is $cmp->lower( of_two('NumCmp'), '%Slot', $slot, $i2 )->result->op,   'Select', '<=> of a scalar may be undef';
    is_deeply ops( $cmp->lower( of_two('StrLt'), 'i1', $str, $str ) ), [ 'StrCmp', 'Const', 'Cmp' ], 'two strings of bytes';
    is_deeply ops( $cmp->lower( of_two('StrCmp'), 'i64', $slot, $slot ) ), ['StrCmpS'], 'two that may be tagged utf8';
    my $not = $f->make( 'Not', inputs => [ constant( 'integer', 7, 'Int' ) ] );
    is_deeply ops( $cmp->lower( $not, 'i1', $i7 ) ), [ 'Convert', 'Const', 'Cmp' ], '!x: its truth is 0';
    like dies { $cmp->lower( of_two( 'NumLt', integer => 1 ), 'i1', $i7, $i2 ) }, qr/$REFUSED.*use integer/, '`use integer` refused by name';
};

subtest 'constants' => sub {
    my $consts = Chalk::Target::LLVM::Lowering::Constants->new;
    is $consts->lower( constant( 'integer', 7, 'Int' ), 'i64' )->result->attr->{value}, 7, 'an integer';
    is_deeply ops( $consts->lower( constant( 'boolean', 1, 'Boolean' ), 'i1' ) ), ['Const'], 'a boolean';
    is_deeply ops( $consts->lower( constant( 'integer', '18446744073709551615', 'Int' ), '%Slot' ) ), ['ConstUV'], 'past IV_MAX';
    is_deeply ops( $consts->lower( constant( 'undef', undef, 'Undef' ), '%Slot' ) ), ['Undef'], 'undef';
    my $s = $consts->lower( constant( 'string', 'ab', 'Str' ), '%Str' );
    is_deeply [ ops($s)->@*, $s->strings->[0]->@[ 2, 3 ] ], [ 'ConstStr', 'ab', false ], 'a string, its text asked for';
    my $wide = $consts->lower( constant( 'string', "\x{263a}", 'Str' ), '%Slot' );
    is_deeply [ ops($wide)->@*, $wide->strings->[0][2] ], [ 'ConstUtf8', "\xe2\x98\xba" ], 'a UTF-8 one: its bytes';
    like dies { $consts->lower( constant( 'integer', '99999999999999999999999', 'Int' ), 'i64' ) }, qr/$REFUSED.*past what an i64 holds/, 'too large for an i64';
    like dies { $consts->lower( constant( 'integer', 7, 'Int' ), '%Slot' ) }, qr/$REFUSED/, 'a value typed a scalar is not made undef';
    for my $type (qw(regex ref glob code)) {
        like dies { $consts->lower( constant( $type, 'x', 'Scalar' ), '%Slot' ) }, qr/$REFUSED.*$type/, "a $type constant refused";
    }
};

subtest 'strings' => sub {
    my $strings = Chalk::Target::LLVM::Lowering::Strings->new;
    my $of      = sub ( $op, $stamp ) { my $n = of_two($op); $n->set_stamp( Chalk::MOP::Type->named($stamp) ); $n };
    is_deeply ops( $strings->lower( $of->( 'Concat', 'Str' ), '%Str', $str, $i7 ) ), [ 'Convert', 'Concat' ], 'of bytes';
    is_deeply ops( $strings->lower( $of->( 'Concat', 'Str' ), '%Slot', $slot, $str ) ), [ 'ConstBox', 'ConcatS' ], 'of a scalar';
    is_deeply ops( $strings->lower( $of->( 'Repeat', 'Str' ), '%Str', $str, $i2 ) ), ['Repeat'], 'bytes repeated';
    is_deeply ops( $strings->lower( $of->( 'Repeat', 'Str' ), '%Slot', $slot, $i2 ) ), [ 'SlotUstr', 'Repeat', 'Convert' ], 'a scalar repeated';
    like dies { $strings->lower( $of->( 'Repeat', 'List' ), '%Array*', $slot, $i2 ) }, qr/$REFUSED.*a list repeated/, 'a list repeated is refused';
};

subtest 'variables' => sub {
    my $variables = Chalk::Target::LLVM::Lowering::Variables->new;
    my $start     = $f->make('MemStart');
    my $variable  = sub ( $sigil, $symbol, %more ) { $f->make( 'EntryDef', package => 'main', sigil => $sigil, symbol => $symbol, %more ) };
    my $read      = $variables->lower( $variable->( '$', 'x_y', mem_in => $start ), '%Slot' );
    is_deeply ops($read), [ 'GAddr', 'MopLoad' ], 'a read';
    is_deeply $read->globals, [ [ 'main::x_y', '@g_main_3A_3Ax__y' ] ], '... its global asked for';
    my $write = $variables->lower( $f->make( 'EntryWrite', inputs => [ $variable->( '$', 'x' ), constant( 'integer', 7, 'Int' ) ] ), '%Slot', $i7 );
    is_deeply ops($write), [ 'Convert', 'GAddr', 'MopStore' ], 'a store';
    is $write->result->op, 'Convert', '... whose value is what was stored';
    my $glob = $f->make( 'EntryWrite', inputs => [ $variable->( '$', 'x' ), constant( 'integer', 7, 'Int' ) ], binds => 1 );
    like dies { $variables->lower( $glob, '%Slot', $slot ) }, qr/${REFUSED}a glob assigned a reference: \$main::x\)/, 'a glob assigned is refused';
    like dies { $variables->lower( $variable->( '$', 'x' ), '%Slot' ) }, qr/$REFUSED\$main::x read at no one point/, 'a read that no store is known to come before or after';
    for my $case ( [ '$', '_', '$_' ], [ '$', '@', '$@' ], [ '$', "\x17", '$^W' ], [ '$', 'ENV', '$ENV' ] ) {
        my ( $sigil, $symbol, $name ) = @$case;
        like dies { $variables->lower( $variable->( $sigil, $symbol, mem_in => $start ), '%Slot' ) }, qr/${REFUSED}the special variable \Q$name\E\)/, "$name refused";
    }
    like dies { $variables->lower( $variable->( '@', 'x', mem_in => $start ), '%Slot' ) }, qr/$REFUSED\@main::x\)/, 'an array refused';
};

subtest 'defined' => sub {
    my $defined = $f->make( 'Defined', inputs => [ constant( 'undef', undef, 'Undef' ) ] );
    my $piece   = Chalk::Target::LLVM::Lowering::Logic->new->lower( $defined, 'i1', $i7 );
    is_deeply ops($piece), [ 'Convert', 'Defined' ], 'of a scalar';
    is $piece->result->type, 'i1', '... a truth';
};

subtest 'print' => sub {
    my $print = Chalk::Target::LLVM::Lowering::Print->new;
    my $node  = $f->make( 'Print', inputs => [ constant( 'integer', 7, 'Int' ), constant( 'string', 'ab', 'Str' ) ] );
    my $piece = $print->lower( $node, 'i64', $i7, $str );
    is_deeply ops($piece), [qw(Convert Print Print Const)], 'one Print an operand, then its value';
    is $piece->result->attr->{value}, 1, '... which is 1';
    $node->set_has_filehandle(1);
    like dies { $print->lower( $node, 'i64', $i7, $str ) }, qr/$REFUSED.*filehandle/, 'a print to a handle refused';
};

# THE FAMILIES DO NOT CALL EACH OTHER, nor what calls them: that circle is what the old builder is.
for my $family (qw(Convert Constants Arithmetic Comparisons Logic Print Strings Variables)) {
    open my $fh, '<:utf8', "lib/Chalk/Target/LLVM/Lowering/$family.pm" or die $!;
    my $text = join '', <$fh>;
    my @named = sort grep { $_ ne $family && $_ ne 'Convert' } $text =~ /Lowering::(\w+)/g;
    is_deeply \@named, [], "$family names no other family";
    unlike $text, qr/\bLLVM::(?:Assembler|Order|Repr|Builder)\b/, "$family names nothing that calls it";
}

done_testing;
