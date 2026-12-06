my $x = "a"; sub c { $x = 9; "c" } sub r { return ($x x 1, c()) } print join(",", map { $_ // "u" } r()), "\n";
