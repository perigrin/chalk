my $x = "a"; sub c { undef $x; "c" } sub r { return (defined($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
