my @x = (1); my $r = \@x; sub c { $x[0] = 9; "c" } my @l = (@$r, c()); print join(",", map { $_ // "u" } @l), "\n";
