my ($x, $y, $s, @a) = (4, 0, "abc"); sub c { $y = 5; 0 } my @l = (($y = chr 65), c()); print "@l\n";
