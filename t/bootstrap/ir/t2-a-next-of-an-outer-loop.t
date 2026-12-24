# ABOUTME: `next LABEL`: the label is the loop's own statement's, whatever statements its list holds; and
# ABOUTME: `next LABEL unless C` in an if is an edge to that loop, as `next LABEL if C` is.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


sub same ( $src, $name ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

same( <<'EOP', q{a grep block of two statements in the list} );
use v5.42; sub f (@l) { my @o; T: for my $t (grep { my $x = $_; $x > 1 } @l) { for my $u (1 .. 3) { next T if $u == $t; push @o, "$t$u" } push @o, "e" } return "@o" } print f(1, 2, 4, 3), "\n";
EOP

same( <<'EOP', q{a labelled loop in the list, a last} );
use v5.42; my @o; A: for my $t (map { my $x = $_; B: for my $y (1, 2) { next B if $y == 1; $x += $y } $x } 1 .. 3) { for my $u (3, 5) { last A if $u == $t; push @o, "$t$u" } } print "@o\n"; X: for my $i (1 .. 3) { if ($i) { Y: for my $j (1 .. 3) { next X if $j == 2; print "$i$j " } } } print "\n";
EOP

same( <<'EOP', q{unless, in an if in a while} );
use v5.42; sub f (@l) { my @o; T: for my $t (@l) { my @q = (1 .. 4); while (defined(my $n = shift @q)) { if ($n > 2) { next T unless $t > 1; next } push @o, "$t$n" } push @o, "e$t" } return "@o" } print f(1, 2, 3), "\n";
EOP

same( <<'EOP', q{unless, in an if in a foreach} );
use v5.42; sub f (@l) { my @o; T: for my $t (@l) { for my $n (1 .. 4) { if ($n > 2) { next T unless $t > 1; next } push @o, "$t$n" } push @o, "e$t" } return "@o" } print f(1, 2, 3), "\n";
EOP

same( <<'EOP', q{a last} );
use v5.42; sub f (@l) { my @o; T: for my $t (@l) { my @q = (1 .. 4); while (defined(my $n = shift @q)) { if ($n > 2) { last T if $t > 2; push @o, "k"; next } push @o, "$t$n" } push @o, "e$t" } return "@o" } print f(1, 2, 3, 4), "\n";
EOP

same( <<'EOP', q{after an || of conditions} );
use v5.42; sub f (@l) { my @o; T: for my $t (@l) { my @q = (1 .. 4); my %s; while (defined(my $n = shift @q)) { next if $s{$n}++; if ($n > 2 && $n < 9 || $n == 7) { next T unless $t > 1; next; } next if $n == 1; push @q, grep { $_ < 5 } $n + 1; } push @o, "e$t" } return "@o" } print f(1, 2, 3), "\n";
EOP

same( <<'EOP', q{values either side of it} );
use v5.42; sub f (@l) { my @o; T: for my $t (@l) { for my $n (1 .. 4) { my $k = 0; if ($n > 1) { $k++; push @o, "a"; next T unless $t > 1; $k += 2; push @o, "k$k" } push @o, "$t$n$k" } push @o, "e$t" } return "@o" } print f(1, 2, 3), "\n";
EOP

same( <<'EOP', q{C || next LABEL} );
use v5.42; sub f ($c, @l) { my @o; my $k = 0; T: for my $t (@l) { for my $n (1 .. 3) { if ($n > 1) { $k = $n * 10; $c->($t) || next T; $k++ } push @o, "$t$n$k" } push @o, "e$k" } return "@o $k" } print f(sub ($x) { $x != 2 }, 1, 2, 3), "\n";
EOP

done_testing;
