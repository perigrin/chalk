my @x = (1, 2); sub c { push @x, 3; "c" } sub r { return (scalar(@x), c()) } print join(",", map { $_ // "u" } r()), "\n";
