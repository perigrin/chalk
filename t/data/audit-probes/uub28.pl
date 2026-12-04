my ($x, $y, $s, @a) = (4, 0, "abc"); my @l = (($y = rindex($s, "b")), $y = 5); print "@l\n";
