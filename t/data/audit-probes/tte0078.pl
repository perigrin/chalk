my $x = "ab"; sub c { chop($x); "c" } my @l = reverse($x, c()); print join(",", map { $_ // "u" } @l), "\n";
