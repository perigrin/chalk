my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = map { $_ } (reverse @x, c()); print "@t\n";
