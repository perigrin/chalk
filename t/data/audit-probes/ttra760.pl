my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { return (c(), sort { $a <=> $b } @x) } print join(",", r()), "\n";
