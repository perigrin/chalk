my $x = "abc"; sub c { $x = "xyz"; "c" } sub r { return (substr($x, 0, 1), c()) } print join(",", map { $_ // "u" } r()), "\n";
