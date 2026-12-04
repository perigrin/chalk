my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } my ($p, $q) = (${$q[0]}, c()); print join(",", map { $_ // "u" } $p, $q), "\n";
