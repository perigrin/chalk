my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my ($p, @rest) = (map { @$_ } @x, c()); print "$p @rest\n";
