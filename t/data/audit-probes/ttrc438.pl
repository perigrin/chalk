my %x = (k => 1); sub c { $x{k} = 9; "c" } sub r { return (delete $x{k}, c()) } print join(",", map { $_ // "u" } r()), "\n";
