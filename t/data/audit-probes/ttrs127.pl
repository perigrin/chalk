our @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { do { (@x, c()) } } print join(",", r()), "\n";
