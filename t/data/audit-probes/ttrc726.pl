my $x = "a"; sub c { $x = "z"; "c" } sub r { return (reverse($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
