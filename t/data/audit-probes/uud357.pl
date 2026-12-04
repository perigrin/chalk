my $x = 1; sub c { $x = 9; "c" } my @l = (do { $x if 1 }, c()); print join(",", map { $_ // "u" } @l), "\n";
