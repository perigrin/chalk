my @x = (1, 2); my @l = map { $x[1] = 9; $_ } @x; print "@l\n";
