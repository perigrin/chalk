my $x = 1; sub st { $_[0] = 9 } print join(",", map { st($x); $_ // "u" } $x), "\n";
