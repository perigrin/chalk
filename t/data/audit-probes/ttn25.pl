my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub P::r { return (@$r, c()) } print join(",", P->r), "\n";
