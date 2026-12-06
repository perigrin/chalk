my @x = (1, 2); sub c { push @x, 3; "c" } my @l = ($#x, c()); print join(",", map { $_ // "u" } @l), "\n";
