my $x = "ab"; sub c { $x = "CD"; "c" } my ($p, $q) = (lc($x), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
