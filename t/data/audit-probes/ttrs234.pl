my ($x, $y) = (1, 2); my @rf = \($x, $y); ${$rf[1]} = 9; print "$y\n";
