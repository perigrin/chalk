my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { if ($_[0]) { return ($x[1], c()) } return } print join(",", r(1)), "\n";
