my $x = "a"; sub c { $x = 9; "c" } sub r { return (scalar($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
