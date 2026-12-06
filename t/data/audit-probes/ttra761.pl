my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { return (sort { $a <=> $b } @x, c(), sort { $a <=> $b } @x) } print join(",", r()), "\n";
