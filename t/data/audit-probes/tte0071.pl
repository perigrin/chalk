my $x = "ab"; sub c { chop($x); "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
