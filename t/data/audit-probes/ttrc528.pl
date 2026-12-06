my $x = "a"; sub c { $x = 9; "c" } my @l = ($x x 1, c()); print join(",", map { $_ // "u" } @l), "\n";
