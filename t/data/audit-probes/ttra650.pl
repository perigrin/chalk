my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return wantarray ? (reverse @x, c()) : 0 } print join(",", r()), "\n";
