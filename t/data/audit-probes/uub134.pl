my ($s, $y) = ("abc", 0); my @l = (($y = sprintf "%s", $s), $y = 5); print "@l\n";
