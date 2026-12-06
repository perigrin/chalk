my $x = "a"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } substr($x, 0, 1), c()), "\n";
