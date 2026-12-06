my $x = "a"; sub c { $x = 9; "c" } sub r { return (do { 1; $x }, c()) } print join(",", map { $_ // "u" } r()), "\n";
