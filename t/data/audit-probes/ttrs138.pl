my @x = (1, 2); sub three { 3 } sub r { do { (@x, three()) } } print join(",", r()), "\n";
