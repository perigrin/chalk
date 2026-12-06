my @x = (1, 2); sub c { push @x, 3; "c" } print join(",", map { $_ // "u" } scalar(@x), c()), "\n";
