my $x = "a"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } substr($x, 0, 1)), "\n";
