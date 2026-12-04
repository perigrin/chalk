my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } sub r { return ((sort { $a <=> $b } @x), c()) } print join(",", map { $_ // "u" } r()), "\n";
