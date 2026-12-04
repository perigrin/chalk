my @x = (1, 2); sub c { $x[0] = 9; "c" } sub r { return ((grep { 1 } @x), c()) } print join(",", map { $_ // "u" } r()), "\n";
