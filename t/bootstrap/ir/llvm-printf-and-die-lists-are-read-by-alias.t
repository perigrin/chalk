# ABOUTME: `printf` and `die` read their lists by alias when they run, as `print` does: an operand a later
# ABOUTME: item stores is read after that store, or refused by name. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R6: `printf("%s-%s\n", $x[1], c())` with c storing
# $x[1] printed `2-c` for perl's `9-c`; `eval { die $x, c(), "\n" }` `1c` for
# `9c`. perl marks printf's operands OPf_MOD, which B::SoN's operand rule took
# for a store's target; `die` is taken by the walkers before the rule is asked.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s\n", $x[1], c());},                       # trs148
    q{my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s-%s\n", $x[1], c(), "z");},               # tra368
    q{my $x = 1; sub c { $x = 9; "c" } printf("%s-%s\n", $x, c());},
    q{my $x = 1; sub c { $x = 9; "c" } eval { die $x, c(), "\n" }; print $@;},                       # tra419
    q{my @x = (1, 2); sub c { $x[1] = 9; "c" } eval { die $x[1], c(), "\n" }; print $@;},             # tra369
    q{my $x = 1; sub c { $x = 9; "c" } for my $i (1) { eval { die $x, c(), "\n" }; print $@ }},
    q{my $x = 1; my $t = 1; sub c { $x = 9; "c" } eval { die $x, c(), "\n" if $t }; print $@;},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}
# (nothing later stores them: perl's answer)
for my $src (
    q{my @x = (1, 2); sub c { "c" } printf("%s-%s\n", $x[1], c());},
    q{my $x = 1; sub c { "c" } eval { die $x, c(), "\n" }; print $@;},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
