my $f = 0; my $r = "n"; for my $i (1..4) { if ($f) { $r = "y$i"; last } $f = 1 if $i == 2 } print "$r\n";
