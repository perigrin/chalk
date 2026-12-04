my $x = 1; sub c { $x = 9; "c" } sub r { return (($x && $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
