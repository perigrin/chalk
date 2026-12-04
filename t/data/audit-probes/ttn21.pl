my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return scalar(@$r), c(), scalar(@$r) } print join(",", r()), "\n";
