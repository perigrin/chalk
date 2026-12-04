my $x = 0; sub c { $x ||= 5; "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
