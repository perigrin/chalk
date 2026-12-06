my $x = "a"; sub c { $x = 9; "c" } my @l = (eval { $x }, c()); print join(",", map { $_ // "u" } @l), "\n";
