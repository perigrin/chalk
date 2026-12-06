my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return ($x[1], c(), $x[1]) } print join(",", r()), "\n";
