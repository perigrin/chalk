my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t; push @t, reverse @x, c(); print "@t\n";
