my $x = 1; my $z = 1; sub c { $x = 9; "c" } my @l = (($z and $x), c()); print join(",", map { $_ // "u" } @l), "\n";
