my @x = (2, 1); sub c { $x[1] = 9; "c" } my ($p, @rest) = (sort { $a <=> $b } @x, c()); print "$p @rest\n";
