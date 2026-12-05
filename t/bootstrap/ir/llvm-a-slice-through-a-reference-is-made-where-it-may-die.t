# ABOUTME: A slice through a reference (`@$h[0]`, `@$a{a}`, `$r->@[0]`) is made where B::SoN pins it:
# ABOUTME: through the wrong kind it stops where perl dies, unread or not; never a silent answer.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Seventh final audit, V7 (tf62 tn163 tn190): `use strict; my $n = {a => 1};
# my $v = eval { my @c = @$n[0, 1]; 1 }` gave v for perl's died -- the slice
# floated, nothing read it, and it was never made. B::SoN pins it now, on the
# control chain with an Exc edge (as U18's deref); in an eval it is refused
# by name, as U18's are.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

# (of a fresh literal of the other kind B::SoN pins a deref of it with its site, audit 8
# R1; of a value of no known kind it is pinned and made)
for my $src (
    q{use strict; my $n = $ENV{SON_NO_SUCH} // {a => 1}; my @c = @$n[0]; print "lived\n";},                 # unread: perl dies, exit 255
    q{use strict; my $n = $ENV{SON_NO_SUCH} // [1]; my @c = @$n{"a"}; print "lived\n";},
    q{use strict; my $n = $ENV{SON_NO_SUCH} // {a => 1}; my @c = $n->@[0]; print "lived\n";},
    q{use strict; my $n = [1, 2, 3]; for my $i (0 .. 1) { my @x = @$n[$i, $i + 1]; print "@x\n" }},
    q{use strict; my $n = {a => 1, b => 2}; my $c = 1; if ($c) { my @x = @$n{qw(a b)}; print "@x\n" } print "end\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
for my $src (
    q{use strict; my $n = {a => 1}; my $v = eval { my $c = "@$n[0]"; 1 }; print defined $v ? "v" : "died", "\n";},      # tf62
    q{use strict; my $n = [1]; my $v = eval { my @c = @$n{"a"}; 1 }; print defined $v ? "v" : "died", "\n";},          # tn163
    q{use strict; my $n = {a => 1}; my $v = eval { my $c = join ",", @$n[0]; 1 }; print defined $v ? "v" : "died", "\n";},   # tn190
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's die, caught (audit 8 R1: lowered, not refused): $src" ) or diag $why;
}

done_testing;
