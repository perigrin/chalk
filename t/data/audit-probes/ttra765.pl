my @x = (2, 1); sub c { $x[1] = 9; "c" } my @t = (0); unshift @t, sort { $a <=> $b } @x, c(); print "@t\n";
