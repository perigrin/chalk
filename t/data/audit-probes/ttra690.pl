my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = do { reverse @x, c() }; print "@t\n";
