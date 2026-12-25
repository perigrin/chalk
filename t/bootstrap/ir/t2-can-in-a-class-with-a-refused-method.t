# ABOUTME: A module's method B::SoN refuses stops the program that loads the module, by the method's
# ABOUTME: name, whether or not the program calls it or asks can() of it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my $dir = Chalk::Test::Temp->dir;
{
    open my $m, '>', "$dir/RefusedMethodMod.pm" or die $!;
    print $m <<'EOF';
use v5.42; use experimental 'class';
class RefusedMethodMod {
    method fine { return 1 }
    method bad ($x) { return \&$x }
}
1;
EOF
    close $m;
}
my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare( $pl, inc => [$dir] );
}

my $load = 'use v5.42; use RefusedMethodMod; my $o = RefusedMethodMod->new; ';
for my $p (
    q{print $o->can('fine') ? "fine\n" : "none\n"; print $o->fine, "\n";},
    q{print $o->can('nope') ? "yes\n" : "no\n";},
    q{print $o->can('bad') ? "yes\n" : "no\n";},
    q{my $m = 'ba' . (@ARGV ? 'x' : 'd'); print $o->can($m) ? "yes\n" : "no\n";},
    q{print ref $o->bad('main::x'), "\n"; sub x { 1 }},
) {
    my $r = tap("$load$p");
    is $r->{verdict}, 'REFUSED', "refused: $p" or diag explain $r;
    like $r->{why} // '', qr/B::SoN: skipped RefusedMethodMod::bad: GAP:/, '... by the name of the method';
}

done_testing;
