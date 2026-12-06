my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { return wantarray ? (map { @$_ } @x, c()) : 0 } print join(",", r()), "\n";
