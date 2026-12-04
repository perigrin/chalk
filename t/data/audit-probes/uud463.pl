my $x = 1; my $r = \$x; my @l = ($$r, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
