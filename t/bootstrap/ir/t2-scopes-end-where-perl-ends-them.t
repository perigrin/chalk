# ABOUTME: The programs of t/data/scope-ends, each wrong or refused before a review of DESTROY and file handles, print
# ABOUTME: what perl 5.44 prints; those of t/data/scope-ends/stops stop by name. PART=0..3 runs a quarter.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub part (@all) { return defined $ENV{PART} ? @all[ grep { $_ % 4 == $ENV{PART} } 0 .. $#all ] : @all }

my @programs = sort glob 't/data/scope-ends/*.pl';
cmp_ok( scalar @programs, '>=', 181, 'the programs are there' );
for my $pl ( part(@programs) ) {
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $pl ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}
for my $pl ( part( sort glob 't/data/scope-ends/stops/*.pl' ) ) {
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    like( $r->{llvm}{err}, qr/refused at run time: an? (?:END block after|DESTROY stored)/, "$pl stops by name" );
}

done_testing;
