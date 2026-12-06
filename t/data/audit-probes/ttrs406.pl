my @a = (1, 2); sub c { push @a, 9; "c" } print join(",", @a, c()), "\n";
