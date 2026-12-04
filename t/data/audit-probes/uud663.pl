$! = 1; sub c { $! = 2; "c" } my @l = ($!+0, c()); print join(",", map { $_ // "u" } @l), "\n";
