my @x = (1, 2); sub c { push(@x, 9); "c" } my @l = reverse($x[-1], c()); print join(",", map { $_ // "u" } @l), "\n";
