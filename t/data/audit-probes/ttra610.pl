my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { return (c(), map { @$_ } @x) } print join(",", r()), "\n";
