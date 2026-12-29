use v5.42; no warnings;
our $n = 0; package S { sub DESTROY ($s) { $n++ } } my @r; for my $i (1..2) { push @r, bless([], "S") } print "$n "; pop @r; print "$n "; @r = (); print "$n\n";
