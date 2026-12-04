my $x = 1; my $y = 2; my $z = 1; sub c { $x = 9; "c" } my @l = (($z ? $x : $y), c()); print join(",", map { $_ // "u" } @l), "\n";
