my $x = "a"; sub c { $x x= 2; "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
