my $x = \my $y; $y = 1;  sub c { $y = 9; "c" } my @l = ($$x, c()); print join(",", map { $_ // "u" } @l), "\n";
