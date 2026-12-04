my $x = 1; sub c { $x = 9; "c" } my @l = ((1 ? $x : 0), c()); print join(",", map { $_ // "u" } @l), "\n";
