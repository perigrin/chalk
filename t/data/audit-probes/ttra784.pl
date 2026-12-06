my @x = (2, 1); sub c { $x[1] = 9; "c" } my @t = grep { defined } (sort { $a <=> $b } @x, c()); print "@t\n";
