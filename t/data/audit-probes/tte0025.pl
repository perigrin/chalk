my $x = 1; sub c { $x++; "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
