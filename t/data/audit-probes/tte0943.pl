my @x = (1, 2); sub c { push(@x, 9); "c" } sub r { return (pop(@x), c()) } print join(",", map { $_ // "u" } r()), "\n";
