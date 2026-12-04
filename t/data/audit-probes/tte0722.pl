my $x = "ab"; sub c { $x = "CD"; "c" } sub r { return (lc($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
