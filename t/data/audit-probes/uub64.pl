my ($x, $y, $s, @a) = (4, 0, "abc"); my @l = (($y = "$s-$x"), $y = 5); print "@l\n";
