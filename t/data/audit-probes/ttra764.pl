my @x = (2, 1); sub c { $x[1] = 9; "c" } my @t; push @t, sort { $a <=> $b } @x, c(); print "@t\n";
