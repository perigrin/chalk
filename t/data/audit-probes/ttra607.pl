my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { do { (map { @$_ } @x, c()) } } print join(",", r()), "\n";
