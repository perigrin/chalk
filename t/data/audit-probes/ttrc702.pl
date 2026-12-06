my $x = "a"; sub c { $x = "z"; "c" } sub r { return (sprintf("%s", $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
