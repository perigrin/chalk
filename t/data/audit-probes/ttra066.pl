our @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (0); unshift @t, @x, c(); print "@t\n";
