my $x = 1; sub c { $x = 9; "c" } my @l = (do { if (1) { $x } }, c()); print join(",", map { $_ // "u" } @l), "\n";
