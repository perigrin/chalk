my @x = (1, 2); sub c { unshift(@x, 9); "c" } sub r { return ($x[0], c()) } print join(",", map { $_ // "u" } r()), "\n";
