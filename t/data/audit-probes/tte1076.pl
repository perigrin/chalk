my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
