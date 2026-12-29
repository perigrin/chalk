# ABOUTME: Chalk::Grammar::Perl::CoreTable is what tools/build-core-table.pl makes of CORE.tpm now, read
# ABOUTME: with the tables that answer from it; and CORE.tpm is pvm's, byte for byte.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Grammar::Perl::CoreTable;
use Chalk::Grammar::TypedPerl;

my sub slurp ($file) { open my $fh, '<:utf8', $file or die "$file: $!"; local $/; return scalar <$fh> }

# The parser that reads CORE.tpm takes its operators and builtins from the
# committed table. So this is also the fixed point: the table read with itself.
my $made = qx($^X -Ilib -It/bootstrap/lib tools/build-core-table.pl);
is( $?, 0, 'the tool runs' );
ok( $made eq slurp('lib/Chalk/Grammar/Perl/CoreTable.pm'), 'the committed table is what the tool makes' );

SKIP: {
    my ($pvm) = grep { defined && -f } $ENV{PVM_CORE_TPM}, '/home/user/pvm/internal/parse/declarations/CORE.tpm';
    skip 'no checkout of pvm here (PVM_CORE_TPM names its CORE.tpm)', 1 unless $pvm;
    ok( slurp($pvm) eq slurp('lib/Chalk/Grammar/Perl/CORE.tpm'), "CORE.tpm is pvm's" );
}

# What it answers.
my sub declared (@of) { return Chalk::Grammar::Perl::CoreTable::declared(@of) }
is_deeply( declared('abs')->[0]{returns}, ['Num'], 'a builtin' );
is( scalar declared('keys')->@*, 4, 'each declaration of a multi' );
is_deeply( declared( '-', 'infix' )->[0]{returns},  [qw(Num Inf)], 'an infix operator' );
is_deeply( declared( '-', 'prefix' )->[0]{returns}, ['Num'],       'the prefix one of the same name' );
is( scalar declared('isa')->@*, 1, 'the keyword isa' );
is( scalar declared( 'isa', 'infix' )->@*, 1, 'is not its operator' );
is( declared('frobnicate'), undef, 'a name CORE.tpm does not have' );
is( declared( 'push', 'infix' ), undef, 'nor a builtin as an operator' );

# The levels, tightest first: a class is one, and a relation puts it beside another.
my sub levels ($source) {
    return join ' ', map { join '', map { $_->{fixity} eq 'infix' ? $_->{name} : "($_->{name})" } $_->@* }
        Chalk::Grammar::TypedPerl::levels( [ map {
            my ( $name, $fixity, @attributes ) = split;
            { kind => 'sub', name => $name, attributes => [
                map { /(\w+)(?:\((.*)\))?/ ? { name => $1, value => $2 } : () } $fixity, @attributes ] }
        } split /\n/, $source ] )->@*;
}
is( levels("or infix(OR) assoc(left)\n= infix(ASSIGN) tighter(not)\nnot prefix tighter(or)\n, infix(COMMA) looser(=)"),
    '= , (not) or', 'tighter, and looser between two' );
is( levels("+ infix(ADD)\n- infix(ADD)\n! prefix tighter(+)\n- prefix equiv(!)"), '(!)(-) +-', 'one class, and equiv' );
ok( !eval { levels("+ infix(ADD)\n* infix(MUL) tighter(%)"); 1 }, 'a relation to no operator' );
like( $@, qr/\Athe precedence of \* \(infix\): no operator %/, 'is refused by name' );
ok( !eval { levels("+ infix(ADD)\n* infix(MUL)"); 1 }, 'two levels with no relation' );
like( $@, qr/have no order between them/, 'are refused' );

my @core = map { join ' ', sort map { $_->{name} } grep { $_->{fixity} eq 'infix' } $_->@* }
    Chalk::Grammar::Perl::CoreTable::levels()->@*;
is( join( ' / ', grep { length } @core ),
    join( ' / ', '->', '**', '!~ =~', '% * / x', '+ - .', '<< >>', '< <= > >= ge gt isa le lt',
        '!= <=> == cmp eq ne ~~', '& &.', '^ ^. | |.', '&&', '// ^^ ||', '.. ...',
        '%= &&= &.= &= **= *= += -= .= //= /= <<= = >>= ^.= ^= ^^= x= |.= |= ||=', ', =>', 'and', 'or xor' ),
    "perlop's order" );

# The parser's own tables answer from it.
use Chalk::Grammar::Perl::TypeLibrary;
use Chalk::Grammar::Perl::BuiltinTable;
use Chalk::Grammar::Perl::PrecedenceTable;
is_deeply( Chalk::Grammar::Perl::TypeLibrary::get_builtin('substr')->{arg_types}, [qw(Str Num Num Str)], "substr's fourth is a string" );
is_deeply( Chalk::Grammar::Perl::TypeLibrary::get_builtin('defined'),
    { min_arity => 1, max_arity => 1, arg_types => ['Scalar'], return_type => 'Boolean' }, 'a named unary operator' );
is( Chalk::Grammar::Perl::TypeLibrary::get_builtin('lc'), undef, 'the parser checks no builtin it did not' );
is( Chalk::Grammar::Perl::BuiltinTable::fact( 'hex', 'return_type' ), 'Num', 'Int|Inf is a Num' );
is_deeply( Chalk::Grammar::Perl::PrecedenceTable::lookup('=='), { level => 7, assoc => 'nonassoc' }, 'a level, and its associativity' );

done_testing();
