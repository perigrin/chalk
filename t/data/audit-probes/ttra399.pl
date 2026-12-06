my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = ($x[1], map { c() } 1); print "@t\n";
