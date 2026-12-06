my @x = (2, 1); sub c { $x[1] = 9; "c" } my @t = (sort { $a <=> $b } @x, map { c() } 1); print "@t\n";
