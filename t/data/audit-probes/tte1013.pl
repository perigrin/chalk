my $x = 1; sub c { undef($x); "c" } my @l = reverse($x, c()); print join(",", map { $_ // "u" } @l), "\n";
