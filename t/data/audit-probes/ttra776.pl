my @x = (2, 1); sub c { $x[1] = 9; "c" } print "@{[ sort { $a <=> $b } @x, c() ]}\n";
