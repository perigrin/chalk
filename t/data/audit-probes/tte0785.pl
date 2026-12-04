my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } my ($p, $q) = ($$r[0], c()); print join(",", map { $_ // "u" } $p, $q), "\n";
