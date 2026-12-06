our @x = (1, 2); sub c { $x[1] = 9; "c" } my ($p, @rest) = (@x, c()); print "$p @rest\n";
