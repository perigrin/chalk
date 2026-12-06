my $x = 1; sub st { undef $x } print join(",", map { st(); $_ // "u" } $x), "\n";
