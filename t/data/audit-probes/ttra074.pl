our @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (@x, c()) x 2; print "@t\n";
