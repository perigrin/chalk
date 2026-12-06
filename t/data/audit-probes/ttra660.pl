my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (c(), reverse @x) } print join(",", r()), "\n";
