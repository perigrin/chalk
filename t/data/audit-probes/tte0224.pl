my @x = (1, 2); my $i = 0; sub c { $i = 1; "c" } my ($p, $q) = ($x[$i], c()); print join(",", map { $_ // "u" } $p, $q), "\n";
