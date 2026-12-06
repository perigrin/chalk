my $x = "a\n"; sub c { $x = 9; "c" } sub r { return (chomp($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
