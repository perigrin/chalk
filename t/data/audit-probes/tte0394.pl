my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my ($p, $q) = (@$r, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
