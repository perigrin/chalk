my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { if ($_[0]) { return (sort { $a <=> $b } @x, c()) } return } print join(",", r(1)), "\n";
