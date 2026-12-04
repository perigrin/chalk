$! = 1; my @l = ($!+0, $! = 2); print join(",", map { $_ // "u" } @l), "\n";
