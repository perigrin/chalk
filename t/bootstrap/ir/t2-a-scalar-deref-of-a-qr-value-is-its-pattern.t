# ABOUTME: `$$r` of a qr// value is the pattern's string, as perl's (a REGEXP is a scalar);
# ABOUTME: chalk's qr value is a blessed hash, and its scalar deref died.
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

# Eighth final audit, R2 (tri1609 tri1665 tri1699): perl lives, chalk died.
for my $src (
    q{use strict; my $n = qr/x/; my $v = eval { my $c = $$n; 1 }; print defined $v ? "v" : "died", "\n";},
    q{use strict; my $n = qr/ab/i; print $$n, "|", length($$n), "|", "$$n", "\n";},
    q{use strict; sub f { print "$_[0]\n" } my $n = qr/x/; f($$n); my $c = defined $$n; print $c ? "d" : "u", " ", ref($n), "\n";},
    q{use strict; my $n = qr/x/; my $v = eval { $$n = 1; 1 }; print defined $v ? "v" : "died", " ", ref($n), " ", $$n, "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
