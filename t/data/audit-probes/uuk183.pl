my @x = (1); my $r = \@x; sub c { $r->[0] = 9; "c" } my @l = (@x, c()); print join(",", map { $_ // "u" } @l), "\n";
