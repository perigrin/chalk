my $x = 1; sub c { $x = 9; "c" } sub r { do { ($x, c()) } } print join(",", r()), "\n";
