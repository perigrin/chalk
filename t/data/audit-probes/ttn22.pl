my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (@$r, c()) if 1; () } print join(",", r()), "\n";
