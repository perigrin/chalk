# ABOUTME: `$$n` of an undef `my $n` where perl makes the scalar -- B::SoN's Ref[anon], a
# ABOUTME: reference to a new writable scalar -- leaves $n a SCALAR reference, as perl's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

# Eighth final audit, R2 (tri0808 tri0848 tri0853).
for my $src (
    q{use strict; sub f { } my $n = undef; my $v = eval { f($$n); 1 }; print defined $v ? "v" : "died", " ", ref($n) || "undef", "\n";},
    q{use strict; my $n; my $c = defined $$n; print $c ? "d" : "u", " ", ref($n), "\n";},
    q{use strict; my $n = undef; my $v = eval { my $c = \$$n; 1 }; print defined $v ? "v" : "died", " ", ref($n), "\n";},
    q{use strict; sub f { } my $n; f($$n); $$n = 5; print ref($n), " ", $$n, "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
