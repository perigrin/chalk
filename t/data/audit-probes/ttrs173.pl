my @x = (1, 2); sub c { push @x, 9; "c" } sub r { return (c(), @x) } print join(",", r()), "\n";
