my @x = (1, 2); sub r { do { (@x, 3) } } print join(",", r()), "\n";
