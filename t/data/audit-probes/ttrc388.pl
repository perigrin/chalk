my @x = (1, 2); sub c { push @x, 3; "c" } print join(",", map { c(); $_ // "u" } scalar(@x)), "\n";
