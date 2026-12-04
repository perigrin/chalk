my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
