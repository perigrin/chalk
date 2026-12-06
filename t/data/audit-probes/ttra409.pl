my $x = 1; sub c { $x = 9; "c" } sub r { return ($x, c()) } sub w { return r() } print join(",", w()), "\n";
