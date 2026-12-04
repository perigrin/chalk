my $c = 0; for my $e ((1) x 3) { $c++; last if $c == 2 } print "$c\n"; my $s = ""; for my $i (1..2) { for my $e (("k") x $i) { $s .= $e . $i } } print "$s\n";
