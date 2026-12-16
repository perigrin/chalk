# ABOUTME: open "+>" of a path through T2 -- a real file, printed to and closed, or the open
# ABOUTME: failing with $! set: Chalk::Test::Temp->file, which chalk's own tests reach.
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

# ($$ in each name: perl runs the program first, then chalk's build of it)
my $dir = Chalk::Test::Temp->dir;
for my $src (
    q{my $p = "D/a$$"; open my $fh, '+>', $p or die "no: $!\n"; print $fh "hi\n"; print $fh "there\n"; close $fh; print -e $p ? "y\n" : "n\n", -s $p, "\n";},
    q{my $p = "D/none/b$$"; if (open my $fh, '+>', $p) { print "opened\n" } else { print "no: $!\n" }},
    q{my $p = "D/c$$"; open my $fh, '+>', $p or die; close $fh; print -s $p ? "full\n" : "empty\n";},
) { my $r = tap( ( $src =~ s/D/$dir/gr ) . "\n" ); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
