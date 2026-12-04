local $_ = 1; sub c { $_ = 9; "c" } my @l = reverse($_, c()); print join(",", map { $_ // "u" } @l), "\n";
