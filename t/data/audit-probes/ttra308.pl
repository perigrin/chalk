my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { my @k = (1); for my $i (@k) { return (@x[0, 1], c()) } } print join(",", r()), "\n";
