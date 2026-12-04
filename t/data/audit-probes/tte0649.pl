my $x = 1; my $t; sub c { $t = 9; "c" } my ($p, $q) = (($t = $x), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
