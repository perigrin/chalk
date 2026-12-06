my $x = "a"; sub rv { return $x } sub c { $x = 9; "c" } sub r { return (rv(), c()) } print join(",", map { $_ // "u" } r()), "\n";
