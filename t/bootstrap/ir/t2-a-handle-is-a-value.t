# ABOUTME: a handle is a value: returned from a sub, list-assigned, copied, then printed to and
# ABOUTME: closed through the copy; ref of it is GLOB. Chalk::Test::Temp->file returns one.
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
    q{use v5.36; sub mk ($p) { open my $fh, '+>', $p or die; return ( $fh, $p ) } my ( $fh, $p ) = mk("D/a$$"); print $fh "xy\n"; close $fh; print -s $p, "\n";},
    q{open my $fh, '+>', "D/b$$" or die; print ref($fh), "\n";},
    q{open my $fh, '>', \my $buf; my $g = $fh; print $g "hi"; close $g; print $buf, "\n";},
    q{use v5.36; sub mk ($p) { open my $fh, '+>', $p or die; return ( $fh, $p ) } my ( undef, $p ) = mk("D/c$$"); print -e $p ? "y\n" : "n\n";},
) { my $r = tap( ( $src =~ s/D/$dir/gr ) . "\n" ); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
