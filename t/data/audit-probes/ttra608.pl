my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { my @k = (1); for my $i (@k) { return (map { @$_ } @x, c()) } } print join(",", r()), "\n";
