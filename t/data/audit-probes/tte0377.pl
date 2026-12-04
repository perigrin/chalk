my $r = [1, 2]; sub c { $r->[0] = 9; "c" } my ($p, $q) = ($r->[0], c()); print join(",", map { $_ // "u" } $p, $q), "\n";
