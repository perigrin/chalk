# ABOUTME: Each program of t/corpus/flow that T2 compiles prints at its marks what it prints under perl.
# ABOUTME: t/corpus/flow/differs.tsv lists those that do not yet, and why; one that joins it or leaves it fails.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Test::FlowCase qw(flow_cases printing);
use Chalk::CodeGen::Harness::AuditProbe qw(run_all);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;

sub listed ($file) {
    open my $in, '<:encoding(UTF-8)', "t/corpus/flow/$file" or die "t/corpus/flow/$file: $!\n";
    my %why;
    while ( my $line = <$in> ) {
        chomp $line;
        my ( $name, $reason ) = split /\t/, $line, 2;
        $why{$name} = $reason;
    }
    return \%why;
}
my $refused = listed('refused.tsv');
my $differs = listed('differs.tsv');

my %file;
for my $case ( grep { !$refused->{ $_->{name} } } flow_cases() ) {
    my ( $out, $path ) = Chalk::Test::Temp->file('.pl');
    binmode $out, ':encoding(UTF-8)';
    print $out printing($case);
    close $out;
    $file{ $case->{name} } = $path;
}
$ENV{PERL5LIB} = join ':', 't/corpus/flow/lib', $ENV{PERL5LIB} // ();
my $run = run_all( [ sort values %file ], jobs => 3, timeout => 60 );
my $refusals = 0;
for my $name ( sort keys %file ) {
    my ( $verdict, $why ) = ( $run->{ $file{$name} =~ s{.*/|\.pl\z}{}gr } // [ 'LOST', 'no verdict' ] )->@*;
    my $known = delete $differs->{$name};
    if ( $verdict eq 'REFUSED' ) { $refusals++; ok( !defined $known, "$name: refused by T2, and not listed as different" ); next }
    if ( $verdict eq 'SAME' ) { ok( !defined $known, "$name: the same" ) or diag "listed as: $known"; next }
    ok( defined $known, "$name: different, and listed" ) or diag "$name\t$verdict $why";
}
is( join( ', ', sort keys %$differs ), '', 'the list names no other program' );
note "$refusals refused by T2";

done_testing;
