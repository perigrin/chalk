# ABOUTME: $< (the real user id) through T2, read as perl reads it:
# ABOUTME: Chalk::Test::Temp names its run directory by it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{print "$<\n";},
    q{my $r = "/tmp/chalk-test-$<"; print $r =~ /-\d+\z/ ? "y\n" : "n\n";},
    q{print $< + 0 == $< ? "num\n" : "no\n";},
) { my $r = tap("$src\n"); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
