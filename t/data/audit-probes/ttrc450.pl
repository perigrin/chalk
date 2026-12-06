my %x = (k => 1); sub c { delete $x{k}; "c" } sub r { return (exists $x{k}, c()) } print join(",", map { $_ // "u" } r()), "\n";
