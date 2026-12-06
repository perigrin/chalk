my $x = "a b"; sub c { $x = "z"; "c" } sub r { return (split(/ /, $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
