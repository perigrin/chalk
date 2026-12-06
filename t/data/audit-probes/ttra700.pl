my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return wantarray ? (grep { 1 } @x, c()) : 0 } print join(",", r()), "\n";
