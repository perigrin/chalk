my @x = (2, 1); sub c { $x[1] = 9; "c" } print join(",", sort(sort { $a <=> $b } @x, c())), "\n";
