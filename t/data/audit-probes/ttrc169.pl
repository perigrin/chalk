my $x = "a"; sub c { $x = 9; "c" } my @l = ($x || "d", c()); print join(",", map { $_ // "u" } @l), "\n";
