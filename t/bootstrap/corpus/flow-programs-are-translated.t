# ABOUTME: Each program of t/corpus/flow gives graphs with a probe at every mark, or is refused by name;
# ABOUTME: t/corpus/flow/refused.tsv lists those that are, and one that leaves the list or joins it fails.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(flow_cases wires graphs probed);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

open my $list, '<', 't/corpus/flow/refused.tsv' or die "t/corpus/flow/refused.tsv: $!\n";
my %listed;
while ( my $line = <$list> ) {
    chomp $line;
    my ( $name, $why ) = split /\t/, $line, 2;
    $listed{$name} = $why;
}

my @cases = flow_cases();
my $wire  = wires( \@cases );
for my $case (@cases) {
    my ( $bytes, $why ) = $wire->{ $case->{name} }->@*;
    my $graphs = length $bytes ? eval { graphs($bytes) } : undef;
    $why = "load: $@" =~ s/\n.*//sr if length $bytes && !$graphs;
    my $known = delete $listed{ $case->{name} };
    if ( !$graphs ) {
        ok( defined $known, "$case->{name}: refused, and listed" ) or diag "$case->{name}\t$why";
        like( $why, qr/GAP|Can't load loadable object/, '... by name' );
        next;
    }
    ok( !defined $known, "$case->{name}: translated, and not listed" ) or diag "listed as refused: $known";
    is( scalar keys probed($graphs)->%*, scalar $case->{marks}->@*, '... with a probe at each mark' );
}
is( join( ', ', sort keys %listed ), '', 'the list names no other program' );

done_testing;
