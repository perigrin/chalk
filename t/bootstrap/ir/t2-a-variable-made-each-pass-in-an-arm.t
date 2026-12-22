# ABOUTME: A variable made anew each pass (a reference to it outlives the pass) may first be reached
# ABOUTME: in an arm -- after `next if ...`, in an if's block -- when every use is in that arm too.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireInvariant.pm's check, for
# t/bootstrap/ir/loader-checks-a-place.t: `next if $seen{$id}++; my $x =
# $by{$id} or next; ... $memphi->($x)` -- B::SoN puts the rest of the body
# after `next if` in an arm).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(q{my @r; for my $i (1 .. 3) { next if $i == 2; my $x = $i; push @r, \$x } print join(",", map { $$_ } @r), "\n";});
is $r->{verdict}, 'SAME', 'after `next if`' or diag $r->{why} // explain $r;

$r = tap(q{my @r; my @q = (1, 2, 3); while (defined(my $i = shift @q)) { next if $i == 2; my $x = $i or next; push @r, \$x } print join(",", map { $$_ } @r), "\n";});
is $r->{verdict}, 'SAME', 'in a while, `my ... or next`' or diag $r->{why} // explain $r;

$r = tap(q{my @s; for my $i (1 .. 3) { if ($i > 1) { my $y = $i * 10; push @s, \$y } else { my $y = 0; push @s, \$y } } print join(",", map { $$_ } @s), "\n";});
# (B::SoN names both `my $y` alike, `$y` with no targ: one variable to T2,
# made in the first arm and used in the other -- refused, never the first
# arm's cell of an older pass)
ok( $r->{verdict} eq 'REFUSED' || $r->{verdict} eq 'SAME', 'in each arm of an if, its own: refused or perl\'s' ) or diag explain $r;

# NEVER WRONG: `my $x = ... if COND` -- made in the modifier's arm, read after
# it on a pass that skipped it (perl's answer here is "1,3,3").
$r = tap(q{my @r; for my $i (1 .. 3) { my $x = $i if $i != 2; push @r, \$x } print join(",", map { $$_ // "u" } @r), "\n";});
ok( $r->{verdict} eq 'REFUSED' || $r->{verdict} eq 'SAME', 'a `my` under a statement modifier, read after it: refused or perl\'s' ) or diag explain $r;

done_testing;
