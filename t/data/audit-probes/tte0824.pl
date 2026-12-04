my ($x, $y) = (1, 2); sub c { $y = 9; "c" } sub r { return (($x, $y), c()) } print join(",", map { $_ // "u" } r()), "\n";
