my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return wantarray ? (values %h, c()) : 0 } print join(",", r()), "\n";
