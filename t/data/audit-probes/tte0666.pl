my $x = "abc"; sub c { $x = "xyz"; "c" } my ($p, $q) = (substr($x, 0, 1), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
