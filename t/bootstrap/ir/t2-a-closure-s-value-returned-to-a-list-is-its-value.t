# ABOUTME: A sub ending in a call of a closure with captures hands on what the closure gives its
# ABOUTME: caller: in list context its value, not the array T2's code values return (ARRAY(0x...)).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{sub h { my $x = 1; my $f = sub { $x = 9; "v" }; $f->($x, 0) } print h(), "\n";},
    q{sub h { my $x = 1; my $f = sub { $x = 9; "@_" }; return $f->($x, 0) } my @l = h(); print scalar(@l), " @l\n"; my $s = h(); print "$s\n"; print scalar(h()), "\n";},
    q{sub h { my $x = 1; my $f = sub { $x = 9; ($x, 2) }; $f->() } print join("-", h()), "\n"; my $s = h(); print "$s\n";},
    q{sub h { my $x = 1; my $f = sub { $x = 9; $x }; $f->() } sub k { h() } print k(), "\n"; my $s = k(); print "$s\n";},
) {
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
