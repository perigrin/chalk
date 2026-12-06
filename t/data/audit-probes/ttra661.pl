my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (reverse @x, c(), reverse @x) } print join(",", r()), "\n";
