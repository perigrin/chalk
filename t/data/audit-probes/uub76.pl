my ($x, $y, $s, @a) = (4, 0, "abc"); my @l = (($y = ~$x & 3), $y = 5); print "@l\n";
