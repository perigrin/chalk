my @x = (2, 1); sub c { $x[1] = 9; "c" } my @t = do { sort { $a <=> $b } @x, c() }; print "@t\n";
