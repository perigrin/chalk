my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
