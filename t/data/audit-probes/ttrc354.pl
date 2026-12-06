my $x = "a"; sub c { $x = 9; "c" } sub r { return (substr($x, 0, 1), c()) } print join(",", map { $_ // "u" } r()), "\n";
