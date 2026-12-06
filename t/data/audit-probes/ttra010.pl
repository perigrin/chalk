my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (@$r, c()) } sub w { return r() } print join(",", w()), "\n";
