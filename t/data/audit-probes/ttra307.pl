my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { do { (@x[0, 1], c()) } } print join(",", r()), "\n";
