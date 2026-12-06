my $x = "a"; sub c { $x = "zz"; "c" } sub r { return (substr($x, 0), c()) } print join(",", map { $_ // "u" } r()), "\n";
