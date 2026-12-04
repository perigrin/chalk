local $_ = 1; sub c { $_ = 9; "c" } my @l = map { $$_ } \($_, c()); print join(",", map { $_ // "u" } @l), "\n";
