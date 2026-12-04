# ABOUTME: `$x--` hands on a copy of the old value, as `$x++` does; `++$$r` hands on the scalar itself.
# ABOUTME: Perl's answer or a refusal by name. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R19: `g($x--, c())` with c storing $x printed `9,c` for
# perl's `1,c`, and `g($x--)` alone `0` for `1`: the wire handed the call the
# read of $x that the decrement's store also names, and chalk passed it as $x
# itself. `$x++` was right only because its value is `// 0`, a new node.
# `f(++$$r, ++$$r)` is `2,2` in perl (each hands on $$r) and was `1,2`.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $x = 1; sub c { $x = 9; "c" } sub g { join(",", @_) } print g($x--, c()), "\n";},                             # trs235
    q{my $x = 1; sub g { join(",", @_) } print g($x--), "\n";},
    q{my $x = 1; sub c { $x = 9; "c" } for my $e ($x--) { c(); print $e // "u", "\n" }},                                # trc591
    q{my $x = 1; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $x--), "\n";},                            # trc592
    q{my $x = 1; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $x--, c()), "\n";},                            # trc593
    q{my @x; sub f { join ",", map { $_ // "u" } @_ } print f($x[2]--, $x[2]--), "\n";},                                 # trh583
    q{my @x = (1); sub f { join ",", map { $_ // "u" } @_ } print f($x[0]--, $x[0]--), "\n";},                          # trh605
    q{my %x = (k => "a"); sub f { join ",", map { $_ // "u" } @_ } print f($x{k}--, $x{k}--), "\n";},                   # trh649
    q{my $x = {}; sub f { join ",", map { $_ // "u" } @_ } print f($x->{k}--, $x->{k}--), "\n";},                       # trh693
    q{our $x = 1; sub c { $x = 9; "c" } sub g { join(",", @_) } print g($x--, c()), "\n";},
    q{my $r = \my $x; sub f { join ",", map { $_ // "u" } @_ } print f(++$$r, ++$$r), "\n";},                           # trh670
    q{my $r = \my $x; sub f { join ",", map { $_ // "u" } @_ } print f(--$$r, --$$r), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}
# (a read the call takes as a value: a package scalar, an unshared `my`, a deref -- perl's answer)
for my $src (
    q{our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f($x--, $x--), "\n";},                             # trh561
    q{my $x = 5; sub g { join(",", @_) } print g($x--, $x--, $x), "\n";},                                              # trs240
    q{my $r = \my $x; sub f { join ",", map { $_ // "u" } @_ } print f($$r--, $$r--), "\n";},                       # trh671
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
