my @x = (1, 2); my $i = 0; sub c { $x[0] = 9; "c" } my @l = map { $$_ } \($x[$i], c()); print join(",", map { $_ // "u" } @l), "\n";
