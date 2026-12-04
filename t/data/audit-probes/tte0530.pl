my $x = 1; sub c { $x = 9; "c" } my ($p, $q) = (do { $x }, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
