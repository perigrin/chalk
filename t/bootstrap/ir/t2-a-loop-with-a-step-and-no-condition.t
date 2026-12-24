# ABOUTME: `for (my $i = 0; ; $i++)` and `while (1) { ... } continue { ... }` with a next or a last: loops, told from a bare
# ABOUTME: block and its continue by the `unstack` that takes them round.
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

same( <<'EOP', q{a next and a last} );
use v5.42; for (my $i = 0; ; $i++) { next if $i == 1; last if $i > 3; print $i } print "\n";
EOP

same( <<'EOP', q{a next of the loop around it} );
use v5.42; T: for my $t (1 .. 3) { for (my $c = $t; ; $c = $c * 2) { next T unless $c; last if $c > 8; next T if $c == 6; print "$t:$c " } print "end$t " } print "\n";
EOP

same( <<'EOP', q{and one with nothing in its brackets} );
use v5.42; for (my $i = 0; ; $i++) { last if $i > 2; print $i } print "\n"; my $j = 0; for (;;) { $j++; next if $j == 2; last if $j > 3; print $j } print "\n";
EOP

same( <<'EOP', q{left by a return} );
use v5.42; sub f ($n) { for (my $i = 0; ; $i += 2) { return $i if $i >= $n; next if $i == 2; print $i } } print f(5), "\n";
EOP

same( <<'EOP', q{a while with a continue} );
use v5.42; my $i = 0; while (1) { last if $i > 4; next if $i == 2; print $i } continue { $i++ } print "\n";
EOP

same( <<'EOP', q{a step that calls a code value, a labelled next, a while after} );
use v5.42; sub f ($s, $b) { my @o; TIE: for my $t (@$s) { for (my $c = $t; ; $c = $b->($c)) { next TIE unless defined $c; last if $c > 8; next TIE if $c == 6; push @o, "$t:$c" } push @o, "end$t"; my $w = 0; while ($w < 3) { $w++; next TIE if $w == $t; } push @o, "w$t" } return "@o" } print f([1 .. 5], sub ($x) { $x == 5 ? undef : $x * 2 }), "\n";
EOP

same( <<'EOP', q{a next in an if, a continue of two statements} );
use v5.42; my $i = 0; my @o; while (1) { $i++; if ($i == 2) { next } last if $i > 4; push @o, $i } continue { push @o, "c$i"; $i++ if $i == 3 } print "@o\n";
EOP

done_testing;
