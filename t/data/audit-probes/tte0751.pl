local $_ = 1; sub c { $_ = 9; "c" } my ($p, $q) = ($_, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
