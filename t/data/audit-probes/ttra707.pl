my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { do { (grep { 1 } @x, c()) } } print join(",", r()), "\n";
