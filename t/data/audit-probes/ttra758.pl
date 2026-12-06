my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { my @k = (1); for my $i (@k) { return (sort { $a <=> $b } @x, c()) } } print join(",", r()), "\n";
