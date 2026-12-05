# ABOUTME: An anonymous sub that closes over nothing is one code value, as perl's one CV per
# ABOUTME: site; a closure is a new one per evaluation. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R20 (trg019 trs324 trs325 trs327 trs329): each
# evaluation of `sub { 1 }` made a new code value; perl clones only closures.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub mk { sub { 1 } } print mk() == mk() ? "same" : "diff", "\n";},
    q{my @s; push @s, sub { 1 } for 1 .. 2; print $s[0] == $s[1] ? "same" : "diff", "\n";},
    q{sub mk { return sub { "k" } } my %h; $h{mk()}++; $h{mk()}++; print scalar(keys %h), "\n";},
    q{sub mk { my $x; sub { 1 } } print mk() == mk() ? "same" : "diff", mk()->(), "\n";},
    # a closure is still one per evaluation
    q{sub mk { my $x = shift; sub { $x } } my ($a, $b) = (mk(1), mk(2)); print $a == $b ? "same" : "diff", $a->(), $b->(), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
