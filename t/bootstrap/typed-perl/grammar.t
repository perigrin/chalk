# ABOUTME: The Typed Perl grammar (docs/chalk-typed-perl.bnf on docs/chalk-bootstrap.bnf): each form a
# ABOUTME: declaration has, one reading each; and every declaration of CORE.tpm.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib', 't/bootstrap/lib';
use Test::Chalk;
use TestPipeline qw(build_typed_perl_parser parse_declarations);

my $parser = build_typed_perl_parser();

# declared SOURCE -> its declarations; a source with two readings is a failure.
my sub declared ($source) {
    local $ENV{CHALK_COUNT_FILTER_TIES} = 1;
    my $d = parse_declarations( $parser, $source );
    is( scalar $parser->semiring->tie_log->@*, 0, "one reading: $source" );
    return $d->@*;
}

my ($abs) = declared('sub abs (Num $number = $_) Num;');
is( $abs->{name}, 'abs', 'the name' );
is_deeply( $abs->{returns}, ['Num'], 'what it returns' );
is( scalar $abs->{params}->@*, 1, 'one parameter' );
is_deeply( $abs->{params}[0]{type}, ['Num'], 'of this type' );
is( $abs->{params}[0]{name}, '$number', 'and this name' );
is( $abs->{params}[0]{default}, '$_', 'with this default' );
ok( !$abs->{multi}, 'not multi' );

my ($t) = declared('sub f (List[Str|Boolean|Maybe[Int]] @m) Num|NaN|Inf;');
is_deeply( $t->{params}[0]{type}, [ [ 'List', [ 'Str', 'Boolean', [ 'Maybe', ['Int'] ] ] ] ], 'a type in brackets, a union in it' );
is_deeply( $t->{returns}, [qw(Num NaN Inf)], 'a union returned' );

my ($push) = declared('multi sub push (Array \@array, List @list) Int;');
ok( $push->{multi}, 'multi' );
is_deeply( [ map { $_->{name} } $push->{params}->@* ], [ '\@array', '@list' ], 'a parameter taken by reference' );

my ($chomp) = declared('sub chomp :unary (List[Str] \(@args = ($_))) Int;');
is( $chomp->{params}[0]{name}, '\@args', 'a list whose items are taken by reference' );
is( $chomp->{params}[0]{default}, '($_)', 'and its default' );

my ($print) = declared('sub print :strong (FileHandle $fh = select(): List[Str] @args = ($_)) Maybe[Boolean];');
is_deeply( [ map { $_->{invocant} ? 1 : 0 } $print->{params}->@* ], [ 1, 0 ], 'the one before a colon is the invocant' );
is( $print->{params}[0]{default}, 'select()', 'its default ends at the colon' );

my ($select) = declared('multi sub select ($r, $w, $e, Num|Undef $timeout) List;');
is_deeply( [ map { $_->{type} } $select->{params}->@* ], [ undef, undef, undef, [qw(Num Undef)] ], 'a parameter without a type beside one with' );

my ($comma) = declared('multi sub => :infix(COMMA) (List @lhs :bareword, List @rhs) List;');
is( $comma->{name}, '=>', 'a sub named by an operator' );
is_deeply( $comma->{attributes}, [ { name => 'infix', value => 'COMMA' } ], 'an attribute with an argument' );
is_deeply( $comma->{params}[0]{attributes}, [ { name => 'bareword', value => undef } ], 'an attribute of a parameter' );

my ($tie) = declared('sub tie :prototype(\[$@%*]$@);');
is( $tie->{attributes}[0]{value}, '\[$@%*]$@', 'a prototype is its text' );
is( $tie->{params}, undef, 'no signature' );
is( $tie->{returns}, undef, 'and no return type' );
my ($none) = declared('sub time () Int;');
is_deeply( $none->{params}, [], 'an empty signature is one' );

# A declared type as a type of Chalk's lattice.
use Chalk::Grammar::TypedPerl;
for ( [ 'Num' => 'Num' ], [ 'Int|Inf' => 'Num' ], [ 'Str|Undef' => 'Maybe[Str]' ], [ 'Maybe[Int]' => 'Maybe[Int]' ],
    [ 'Optional[Int]' => 'Int' ], [ 'List[Str]' => 'List' ], [ 'Any' => 'Unknown' ], [ 'None' => 'None' ], [ 'Maybe[Scalar]' => 'Scalar' ] )
{
    my ( $written, $name ) = $_->@*;
    is( Chalk::Grammar::TypedPerl::type( ( declared("sub f () $written;") )[0]{returns} )->name, $name, "$written is $name" );
}

# Each of these has a body: Perl's own form keeps its one reading, and the typed ones have one.
for my $source ( 'sub f ($x) { return $x }', 'sub f (Int $x) { return $x }', 'sub f ($x) Int { return $x }',
    'sub f :pure ($x) { return $x }', 'multi sub f ($x) { return $x }', 'sub + ($x, $y) { return $x }' )
{
    local $ENV{CHALK_COUNT_FILTER_TIES} = 1;
    $parser->semiring->flush_tie_log;
    $parser->semiring->reset_cache;
    my $r = $parser->parse_value($source);
    ok( $r && !$r->is_zero, "parses: $source" );
    is( scalar $parser->semiring->tie_log->@*, 0, 'with one reading' );
    ok( !eval { parse_declarations( $parser, $source ); 1 }, 'a .tpm file may not hold it' );
    like( $@, qr/\Aa \.tpm file holds declarations only: (?:multi )?sub /, 'it says so' );
}
ok( !eval { parse_declarations( $parser, "package P;\nmy \$x = 1;" ); 1 }, 'nor another statement' );
like( $@, qr/declarations only: my \$x = 1/, 'which is named' );

my ( $package, $our ) = declared("package Foo::Bar;\nour Int \$count;");
is_deeply( $package, { kind => 'package', name => 'Foo::Bar' }, 'package' );
is_deeply( $our, { kind => 'our', name => '$count', type => ['Int'] }, 'our, with a type' );

# CORE.tpm, whole.
my $core = do { open my $fh, '<:utf8', 'lib/Chalk/Grammar/Perl/CORE.tpm' or die $!; local $/; <$fh> };
my @lines = grep { /\A(?:multi\s+)?sub\s/ } split /\n/, $core;
my @all = declared($core);
is( ( shift @all )->{name}, 'CORE', 'package CORE' );
is( scalar @lines, 345, 'CORE.tpm has 345 declarations' );
is_deeply( [ map { $_->{name} } @all ], [ map { /sub\s+(\S+)/ } @lines ], 'and each is read, in order' );

done_testing();
