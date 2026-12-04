my ($x, $y, $s, @a) = (4, 0, "abc"); sub c { $y = 5; 0 } my @l = (($y = rindex($s, "b")), c()); print "@l\n";
