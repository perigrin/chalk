my ($s, $y) = ("abc", 0); my @l = (($y = substr $s, 1), $y = 5); print "@l\n";
