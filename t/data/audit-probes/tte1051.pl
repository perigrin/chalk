my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } my @l = map { $$_ } \($x, c()); print join(",", map { $_ // "u" } @l), "\n";
