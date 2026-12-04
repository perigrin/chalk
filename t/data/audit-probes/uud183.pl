my @a = (1,2,3); sub c { $a[1] = 9; "c" } my @l = (map({ $_ + 0 } @a), c()); print join(",", map { $_ // "u" } @l), "\n";
