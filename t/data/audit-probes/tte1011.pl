my $x = 1; sub c { undef($x); "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
