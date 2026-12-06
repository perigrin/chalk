my @x = (1, 2); sub c { $x[1] = 9; "c" } my ($p, @rest) = (reverse @x, c()); print "$p @rest\n";
