my $x = 1; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $x += 0), "\n";
