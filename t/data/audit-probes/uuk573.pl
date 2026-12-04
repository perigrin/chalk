our $x = 1; sub c { $x = 9; "c" } my @l = ((local $x = 5), c()); print join(",", map { $_ // "u" } @l), "\n";
