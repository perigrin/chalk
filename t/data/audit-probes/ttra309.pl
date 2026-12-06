my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (@x[0, 1], c()) } sub w { return r() } print join(",", w()), "\n";
