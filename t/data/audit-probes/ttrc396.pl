my @x = (1, 2); sub c { push @x, 3; "c" } my @l = ($x[-1], c()); print join(",", map { $_ // "u" } @l), "\n";
