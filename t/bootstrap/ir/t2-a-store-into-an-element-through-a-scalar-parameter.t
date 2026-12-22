# ABOUTME: A store into an element through a scalar signature parameter, `sub ($n) { $n->[0]{x} = 1 }`,
# ABOUTME: is a store into the array it references -- not into the parameter's own slot (a crash).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t/bootstrap/ir/loader-checks-a-place.t: `sub ($n) {
# $n->[2]{mem_in} = 1 }`). array_of took a scalar parameter for a slurpy
# array's copy: t2_aset was handed the %Slot -- lli crashed.

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $case (
    [ q{use v5.36; my $f = sub ($n) { $n->[0]{x} = 1 }; my $g = [ {} ]; $f->($g); print "$g->[0]{x}\n";}, 'a closure\'s' ],
    [ q{use v5.36; sub f ($n) { $n->[2]{x} = 1 } my $g = [ {}, {}, {} ]; f($g); print "$g->[2]{x}\n";}, 'a named sub\'s' ],
    [ q{use v5.36; sub f ($n) { $n->[1] = 7 } my $g = [ 0, 0 ]; f($g); print "@$g\n";}, 'a plain element' ],
    [ q{use v5.36; sub f ($n, @rest) { $n->[0] = scalar @rest } my $g = [0]; f($g, 1, 2); print "@$g\n";}, 'beside a slurpy array' ],
) {
    my $r = tap( $case->[0] );
    is $r->{verdict}, 'SAME', $case->[1] or diag $r->{why} // explain $r;
}

done_testing;
