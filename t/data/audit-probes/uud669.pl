$, = ""; sub c { $0 = "z"; "c" } my @l = ($0 ne "", c()); print join(",", map { $_ // "u" } @l), "\n";
