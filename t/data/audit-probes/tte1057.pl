my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
