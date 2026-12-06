my @x = (1, 2); sub c { $x[0] = 9; "c" } print join(",", map { c(); $_ // "u" } shift(@x)), "\n";
