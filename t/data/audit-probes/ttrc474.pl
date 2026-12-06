my %x = (k => 1); sub c { %x = (j => 2); "c" } sub r { return (keys %x, c()) } print join(",", map { $_ // "u" } r()), "\n";
