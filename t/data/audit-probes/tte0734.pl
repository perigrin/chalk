"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my ($p, $q) = ($1, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
