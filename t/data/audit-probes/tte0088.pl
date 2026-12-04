my $x = 1; my $r = \$x; sub c { $$r = 9; "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
