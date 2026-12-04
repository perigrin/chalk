my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (@$r[0, 1], c()) } print join(",", r()), "\n";
