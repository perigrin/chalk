my $x = "a"; my $k = 1; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $k ? $x : "d"), "\n";
