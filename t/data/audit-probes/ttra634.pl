my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my @t = grep { defined } (map { @$_ } @x, c()); print "@t\n";
