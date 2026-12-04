my $x = 1; my $r = \$x; my @l = ($x, $$r = 9); print join(",", map { $_ // "u" } @l), "\n";
