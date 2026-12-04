my $x = 1; sub c { $x = 9; "c" } my @l = reverse(($x .= "a"), c()); print join(",", map { $_ // "u" } @l), "\n";
