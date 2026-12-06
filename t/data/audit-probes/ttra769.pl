my @x = (2, 1); sub c { $x[1] = 9; "c" } eval { die sort { $a <=> $b } @x, c(), "\n" }; print $@;
