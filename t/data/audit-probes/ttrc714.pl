my $x = "a"; sub c { $x = "z"; "c" } sub r { return (join("", $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
