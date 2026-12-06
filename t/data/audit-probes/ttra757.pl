my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { do { (sort { $a <=> $b } @x, c()) } } print join(",", r()), "\n";
