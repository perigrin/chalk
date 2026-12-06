my %x = (k => 1); sub c { $x{k} = 9; "c" } my @l = (values %x, c()); print join(",", map { $_ // "u" } @l), "\n";
