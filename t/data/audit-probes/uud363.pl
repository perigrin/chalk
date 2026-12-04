my $x = 1; sub c { $x = 9; "c" } my @l = (do { unless (0) { $x } else { 0 } }, c()); print join(",", map { $_ // "u" } @l), "\n";
