my $x = "a"; sub c { $x = 9; "c" } my @l = (do { 1; $x }, c()); print join(",", map { $_ // "u" } @l), "\n";
