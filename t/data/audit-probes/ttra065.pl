our @x = (1, 2); sub c { $x[1] = 9; "c" } my @t; push @t, @x, c(); print "@t\n";
