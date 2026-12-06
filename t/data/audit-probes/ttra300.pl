my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return wantarray ? (@x[0, 1], c()) : 0 } print join(",", r()), "\n";
