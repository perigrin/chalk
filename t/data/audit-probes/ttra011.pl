my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (c(), @$r) } print join(",", r()), "\n";
