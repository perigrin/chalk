my @x = (1, 2); sub r { do { 1; (@x, 3) } } print join(",", r()), "\n";
