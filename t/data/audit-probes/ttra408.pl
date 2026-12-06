my $x = 1; sub c { $x = 9; "c" } sub r { my @k = (1); for my $i (@k) { return ($x, c()) } } print join(",", r()), "\n";
