our $x = 1; sub c { $x = 9; "c" } my ($p, $q) = ($main::x, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
