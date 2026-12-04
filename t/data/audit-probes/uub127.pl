my ($s, $y) = ("abc", "q"); my @l = (($y .= $s), $y = 5); print "@l\n";
