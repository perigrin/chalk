our @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (@x, c()) } print join(",", r()), "\n";
