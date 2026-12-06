my %x = (k => 1); sub c { %x = (j => 2); "c" } my @l = (keys %x, c()); print join(",", map { $_ // "u" } @l), "\n";
