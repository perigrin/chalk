my $x = 0; sub c { $x ||= 5; "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
