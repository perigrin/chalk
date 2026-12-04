my $x = "a"; sub c { $x x= 2; "c" } my ($p, $q) = ($x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
