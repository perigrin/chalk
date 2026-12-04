my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (map { $_ } @$r), c() } print join(",", r()), "\n";
