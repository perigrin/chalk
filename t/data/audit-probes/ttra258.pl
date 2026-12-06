my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { my @k = (1); for my $i (@k) { return (values %h, c()) } } print join(",", r()), "\n";
