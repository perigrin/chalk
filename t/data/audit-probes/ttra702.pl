my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { if ($_[0]) { return (grep { 1 } @x, c()) } return } print join(",", r(1)), "\n";
