our @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (c(), @x) } print join(",", r()), "\n";
