my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
