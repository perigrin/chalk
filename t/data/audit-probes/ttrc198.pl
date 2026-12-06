my $x = "a"; my $k = 1; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $k ? $x : "d", c()), "\n";
