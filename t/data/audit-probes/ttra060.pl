our @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (@x, c()) } sub w { return r() } print join(",", w()), "\n";
