my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return (values %h, c(), values %h) } print join(",", r()), "\n";
