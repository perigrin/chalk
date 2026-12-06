my @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", map { c(); $_ // "u" } $x[$#x]), "\n";
