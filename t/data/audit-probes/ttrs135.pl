my @x = (1, 2); sub r { my @l = do { (@x, 3) }; @l } print join(",", r()), "\n";
