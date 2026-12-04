my $x = 1; my $z = 0; sub c { $x = 9; "c" } my ($p, $q) = (($z ? 0 : $x), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
