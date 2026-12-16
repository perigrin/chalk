# ABOUTME: mkdir through T2 -- as a statement and as a value (1 or 0), with $! where it fails:
# ABOUTME: Chalk::Test::Temp's root() and dir(), which chalk's own tests reach.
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

# (perl runs the program, then chalk's build of it, in one directory: each
# names what it makes by its process, $$, as Chalk::Test::Temp does)
my $dir = Chalk::Test::Temp->dir;
for my $src (
    q{mkdir "D/a$$"; print -d "D/a$$" ? "y\n" : "n\n";},
    q{mkdir "D/b$$" or die "no: $!\n"; print "made\n";},
    q{my $r = "D/c$$"; mkdir $r unless -d $r; die "cannot make $r: $!\n" unless -d $r; print "ok\n";},
    q{print mkdir("D/d$$"), mkdir("D/d$$") ? "" : " $!", "\n";},
) {
    my $r = tap( ( $src =~ s/D/$dir/gr ) . "\n" );
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
