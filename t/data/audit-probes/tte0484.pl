my $x = 1; my $z = 0; sub c { $x = 9; "c" } sub r { return (($z || $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
