# ABOUTME: `?:` with a `next` or `last` in an arm, its value taken: the other arm's value, on the way that stays. An if in
# ABOUTME: a `while (1)` whose arm ends in a next joins inside the loop, not at the other arm's start on the next pass.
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

same( <<'EOP', q{a `// next` in an arm} );
use v5.42; sub d ($a, $k) { return undef if $k == 3; int($a / $k) } for my $k (1 .. 5) { my $t = $k > 4 ? 0 : (d(10, $k) // next) + 1; print "$k:$t\n" } print "end\n";
EOP

same( <<'EOP', q{one nested in a call's argument} );
use v5.42; sub d ($a, $k) { return undef if $k == 3; int($a / $k) } sub f (@k) { my $m; for my $k (@k) { my $t = $k > 4 ? 0 : d(d(20, $k) // next, 2) // next; $m = $t if !defined $m || $t < $m; print "$k:$t\n" } return $m } print f(1, 2, 3, 4), " ", f(3) // "none", " ", f(1, 5), "\n";
EOP

same( <<'EOP', q{a value set before a guarded last} );
use v5.42; sub f ($s) { my $r = ''; my $first = 1; while (1) { my $arrow = $s =~ /\G->(?=[\[{])/gc; last unless $s =~ /\G([\[{])/gc; my $open = $1; my $style = $open eq '[' ? 'array' : 'hash'; $r .= ($style eq 'array' ? '@' : '%') . "x" if $first && !$arrow; $first = 0; $s =~ /\G\w+[\]}]/gc; $r .= $style } return $r } print f("[1]{a}"), "|", f("->[1]"), "|", f("x"), "\n";
EOP

same( <<'EOP', q{the arm is the next} );
use v5.42; for my $i (1 .. 4) { my $x = $i == 2 ? next : $i * 2; print "$x\n" } print "end\n";
EOP

same( <<'EOP', q{the arm is a last} );
use v5.42; for my $i (1 .. 4) { my $x = $i == 3 ? last : $i * 2; print "$x\n" } print "end\n";
EOP

same( <<'EOP', q{an op= of it} );
use v5.42; sub g ($i) { $i } my $s = 0; for my $i (1 .. 4) { $s += $i < 3 ? g($i) : $i == 3 ? next : 100; print "$s\n" } print "end $s\n";
EOP

same( <<'EOP', q{pushed} );
use v5.42; my @r; for my $i (1 .. 4) { push @r, $i == 2 ? next : ($i, 7); } print "@r\n";
EOP

same( <<'EOP', q{an elsif ending in a next, in while (1)} );
use v5.42; sub f ($s) { my @r; my $i = 0; my @c = split //, $s; while (1) { my $c = $c[$i] // die "end\n"; last if $c eq ']'; my $lo; if ($c eq '\\') { $i++; my $e = $c[$i] // die "bare\n"; if ($e =~ /\A[dws]\z/) { push @r, "S$e"; $i++; next } die "no $e\n" if $e =~ /\A[DW]\z/; $lo = ord $e } else { $lo = ord $c; $i++ } push @r, $lo } return "@r" } print f('a\\db]'), "\n"; print eval { f('a\\D]') } // $@; print eval { f('ab') } // $@;
EOP

same( <<'EOP', q{a nested if ending in a die, in while (1)} );
use v5.42; sub f ($s) { my @r; my $i = 0; my @c = split //, $s; while (1) { my $c = $c[$i] // die "end\n"; last if $c eq ']'; my $lo = ord $c; $i++; if (($c[$i] // '') eq '-' && ($c[$i + 1] // ']') ne ']') { $i++; my $h = $c[$i]; my $hi; if ($h eq '\\') { $i++; die "short\n" if ($c[$i] // '') =~ /\A[dw]\z/; $hi = ord $c[$i]; $i++ } else { $hi = ord $h; $i++ } die "range\n" if $lo > $hi; push @r, "$lo-$hi"; next } push @r, $lo } return "@r" } print f('a-cx]'), "\n", f('a-\\z]'), "\n"; print eval { f('c-a]') } // $@; print eval { f('a-\\d]') } // $@;
EOP

done_testing;
