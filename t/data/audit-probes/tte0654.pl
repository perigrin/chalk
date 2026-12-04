my $x = 1; my $t; sub c { $t = 9; "c" } sub r { return (($t = $x), c()) } print join(",", map { $_ // "u" } r()), "\n";
