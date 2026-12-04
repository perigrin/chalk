our $x = 1; sub c { $x = 9; "c" } my @l = reverse($main::x, c()); print join(",", map { $_ // "u" } @l), "\n";
