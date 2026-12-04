local $_ = 1; sub c { $_ = 9; "c" } my @l = grep { defined } $_, c(); print join(",", map { $_ // "u" } @l), "\n";
