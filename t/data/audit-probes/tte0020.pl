my $x = 1; sub c { $x++; "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
