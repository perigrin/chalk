my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { do { (%h, c()) } } print join(",", r()), "\n";
