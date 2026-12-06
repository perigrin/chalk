my $x = 1; sub st { $x = 9 } print join(",", map { st(); $_ // "u" } $x), "\n";
