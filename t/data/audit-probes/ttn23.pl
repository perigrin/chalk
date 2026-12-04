my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return wantarray ? (@$r, c()) : 0 } print join(",", r()), "\n";
