# ABOUTME: A signature default by `//=` applies where the argument is undef, by `||=` where it is
# ABOUTME: false, passed or not -- not only where none was passed. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Sixth final audit, U1 (uh01 uh02 ug01 ug02 uf26 uh07 ug06 ...): `sub f($x //= 5)
# { $x } say f(undef)` printed "" for perl's 5. The wire says default_when
# 'undef' / 'false'; T2 took every default for `= 5` (applied when absent).
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{use v5.38; sub f($x //= 5) { $x } say f(), f(undef), f(0), f(3);},                     # ug01
    q{use v5.38; sub f($x ||= 5) { $x } say f(), f(undef), f(0), f(3), f(""), f("0.0");},    # ug02 uh17
    q{use v5.38; sub f($x, $y //= 7, $z ||= 8) { "$x$y$z" } say f(1, undef, 0), f(1, 2, 3), f(1);},   # uf26 uh07
    q{use v5.38; my $f = sub ($x ||= "d") { $x }; say $f->(""), $f->("v"), $f->(0);},        # ug06
    q{use v5.38; sub f($x = 5) { defined $x ? "d$x" : "u" } say f(undef), f();},             # `=` stays by count
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
