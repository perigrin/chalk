our @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (@x, map { c() } 1); print "@t\n";
