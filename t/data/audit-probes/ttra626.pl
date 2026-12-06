my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } print "@{[ map { @$_ } @x, c() ]}\n";
