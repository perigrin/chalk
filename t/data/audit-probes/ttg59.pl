my $x = 17; my $p = 1; for (my $d = 2; $d * $d <= $x; $d++) { $p = 0, last if $x % $d == 0 } print $p ? "prime" : "comp", "\n";
