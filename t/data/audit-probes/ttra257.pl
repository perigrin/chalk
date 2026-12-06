my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { do { (values %h, c()) } } print join(",", r()), "\n";
