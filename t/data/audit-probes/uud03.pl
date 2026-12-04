my @a = (1,2,3); sub c { $a[0] = 9; "c" } my @l = (shift(@a), c()); print join(",", map { $_ // "u" } @l), "\n";
