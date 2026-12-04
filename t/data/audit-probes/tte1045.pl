my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
