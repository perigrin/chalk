# ABOUTME: CHALK_T2_CHECK_TYPES=1 at lowering: each boxed value is looked at as it is read, and a program where
# ABOUTME: one is not of the type its node has stops by name. Off, the check is not in the program at all.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Test::FlowCase qw(wire_of);
use Chalk::CodeGen::Harness::LLI;
use Chalk::IR::Loader;
use Chalk::MOP::Type;
use Chalk::Target::LLVM;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

# lowered($source, $type) -> the text of a program whose reads of elements all have that type
my sub lowered ( $source, $type ) {
    my $graphs = Chalk::IR::Loader->load( wire_of("use v5.42; no warnings;\n$source\n") );
    my $main   = $graphs->{'main::__PROGRAM__'};
    $_->set_stamp( Chalk::MOP::Type->named($type) ) for grep { $_->operation eq 'Subscript' } $main->component;
    $_->set_stamp( Chalk::MOP::Type->named('BlessedRef') ) for grep { $_->operation eq 'Call' && ( $_->name // '' ) eq 'bless' } $main->component;
    return Chalk::Target::LLVM->lower( $main->returns->[0], mop => $main->mop );
}
my sub run_of ($text) {
    my ( $fh, $ll ) = Chalk::Test::Temp->file('.ll');
    print $fh $text;
    close $fh;
    my $out = qx($LLI $ll 2>&1);
    return ( $out, $? >> 8 );
}

local $ENV{CHALK_T2_CHECK_TYPES} = 1;
my %value = (
    Undef => 'undef', Boolean => '!!0', Int => '-3', Num => '1.5', Str => '"ab"', ArrayRef => '[1]', HashRef => '{ a => 1 }',
    CodeRef => 'sub { 1 }', ScalarRef => '\my $x', BlessedRef => 'bless( [], "K" )', Regex => 'qr/a/',
);
# (its values run as one program; what is none, one each: the first stops it. A string and a number may be a boolean's)
for my $case (
    [ None           => [],                                          [qw(Undef Int ArrayRef)] ],
    [ Undef          => [qw(Undef)],                                 [qw(Int Str)] ],
    [ Boolean        => [qw(Boolean)],                               [qw(Undef Int Str)] ],
    [ Int            => [qw(Int)],                                   [qw(Num Str Undef)] ],
    [ Num            => [qw(Num Int)],                               [qw(Str)] ],
    [ Str            => [qw(Str Num Int Boolean)],                   [qw(Undef ArrayRef)] ],
    [ ArrayRef       => [qw(ArrayRef)],                              [qw(HashRef BlessedRef Str)] ],
    [ HashRef        => [qw(HashRef)],                               [qw(ArrayRef Regex)] ],
    [ CodeRef        => [qw(CodeRef)],                               [qw(ScalarRef)] ],
    [ ScalarRef      => [qw(ScalarRef)],                             [qw(CodeRef)] ],
    [ Regex          => [qw(Regex)],                                 [qw(BlessedRef)] ],
    [ BlessedRef     => [qw(BlessedRef Regex)],                      [qw(ArrayRef)] ],
    [ Ref            => [qw(ArrayRef HashRef CodeRef ScalarRef BlessedRef Regex)], [qw(Int)] ],
    [ 'Maybe[Int]'   => [qw(Int Undef)],                             [qw(Num)] ],
    [ Scalar         => [ sort keys %value ],                        [] ],
) {
    my ( $type, $its, $others ) = $case->@*;
    my ( $said, $exit ) = run_of( lowered( 'my @a = (' . join( ', ', map { $value{$_} } $its->@* ) . '); for my $i (0 .. $#a) { my $v = $a[$i]; print defined $v ? "d" : "u" }', $type ) );
    is( "$said $exit", join( '', map { $_ eq 'Undef' ? 'u' : 'd' } $its->@* ) . ' 0', "a value of each of $its->@* is a $type" );
    for my $kind ( $others->@* ) {
        ( $said, $exit ) = run_of( lowered( "my \@a = ($value{$kind}, 7); my \$i = \@ARGV; my \$v = \$a[\$i]; print defined \$v ? 'd' : 'u';", $type ) );
        like( "$exit $said", qr/\A255 T2: type check: Subscript at \S+ line [0-9]+ is no \Q$type\E: a value of kind [0-9]+$/, "a value of $kind is no $type" );
    }
}
{
    my ( $said, $exit ) = run_of( lowered( 'my @a = (2**70, 7); my $i = @ARGV; my $v = $a[$i]; print defined $v ? "d" : "u";', 'Int' ) );
    is( "$said $exit", 'd 0', 'a whole number that is too large for 64 bits is an Int' );
    ( $said, $exit ) = run_of( lowered( 'my @a = (9**9**9, 7); my $i = @ARGV; my $v = $a[$i]; print defined $v ? "d" : "u";', 'Int' ) );
    is( $exit, 255, 'infinity is none' );
}
{
    my ( $said, $exit ) = run_of( lowered( 'my @a = (1, "b"); my $n = 0; while ($n < 2) { my $v = $a[$n]; print defined $v ? "d" : "u"; $n++ }', 'Int' ) );
    like( $said, qr/T2: type check: /, 'each time round a loop' );
    is( $exit, 255, '... it is looked at again' );
}
delete $ENV{CHALK_T2_CHECK_TYPES};
{
    my $text = lowered( 'my @a = ("b", 7); my $i = @ARGV; my $v = $a[$i]; print defined $v ? "d" : "u";', 'Int' );
    unlike( $text, qr/t2_check_type/, 'a program made without it has none of it' );
}
done_testing;
