my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } my @l = reverse($$r[0], c()); print join(",", map { $_ // "u" } @l), "\n";
