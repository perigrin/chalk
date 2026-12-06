my $x = 1; sub c { $x = 9; "c" } sub r { return ($x, c(), $x) } print join(",", r()), "\n";
