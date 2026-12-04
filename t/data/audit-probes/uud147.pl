my @a = (1,2,3); sub c { $a[1] = 9; "c" } my @l = ((1, @a)[2], c()); print join(",", map { $_ // "u" } @l), "\n";
