my $x = "a"; sub c { $x = "zzz"; "c" } sub r { return (length($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
