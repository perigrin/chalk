my @x = (1, 2); sub r { return do { (@x, 3) } } print join(",", r()), "\n";
