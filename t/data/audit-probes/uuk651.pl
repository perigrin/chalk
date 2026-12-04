my $x = 1; sub rx { return $x } sub c { $x = 9; "c" } my @l = (rx(), c()); print join(",", map { $_ // "u" } @l), "\n";
