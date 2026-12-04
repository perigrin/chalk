my $x = 1; my $r = \$x; sub c { $x = 9; "c" } my ($p, $q) = ($$r, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
