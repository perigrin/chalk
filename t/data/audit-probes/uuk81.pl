my $x = 1; sub c { $x = 9; "c" } my @l = ((my $t = $x), c()); print join(",", map { $_ // "u" } @l), "\n";
