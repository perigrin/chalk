my @a = (1,2,3); sub c { unshift @a, 9; "c" } my @l = ($a[0], c()); print join(",", map { $_ // "u" } @l), "\n";
