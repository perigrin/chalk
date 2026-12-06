my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { if ($_[0]) { return (values %h, c()) } return } print join(",", r(1)), "\n";
