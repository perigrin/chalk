my $x = "a"; my $k = 1; sub c { $x = 9; "c" } my @l = ($k ? $x : "d", c()); print join(",", map { $_ // "u" } @l), "\n";
