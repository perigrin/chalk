my @x = (2, 1); sub c { $x[1] = 9; "c" } my @t = (sort { $a <=> $b } @x, (1 ? c() : 0)); print "@t\n";
