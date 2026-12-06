my $x = "a"; my $k = 1; sub c { $x = 9; "c" } sub r { return ($k ? $x : "d", c()) } print join(",", map { $_ // "u" } r()), "\n";
