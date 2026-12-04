my $x = 1; my $r = \$x; sub c { $$r++; "c" } my @l = reverse($x, c()); print join(",", map { $_ // "u" } @l), "\n";
