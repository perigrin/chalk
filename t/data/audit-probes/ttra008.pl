my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { do { (@$r, c()) } } print join(",", r()), "\n";
