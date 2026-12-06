my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return (values %h, c()) } sub w { return r() } print join(",", w()), "\n";
