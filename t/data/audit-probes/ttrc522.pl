my $x = "a"; sub c { $x = 9; "c" } sub r { return ($x . "", c()) } print join(",", map { $_ // "u" } r()), "\n";
