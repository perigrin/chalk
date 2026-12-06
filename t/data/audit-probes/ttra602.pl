my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { if ($_[0]) { return (map { @$_ } @x, c()) } return } print join(",", r(1)), "\n";
