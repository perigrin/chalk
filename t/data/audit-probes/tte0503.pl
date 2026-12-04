my $x = 1; sub c { $x = 9; "c" } my @l = reverse(($x && $x), c()); print join(",", map { $_ // "u" } @l), "\n";
