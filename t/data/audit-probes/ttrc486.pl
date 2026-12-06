my %x = (k => 1); sub c { $x{k} = 9; "c" } sub r { return (%x, c()) } print join(",", map { $_ // "u" } r()), "\n";
