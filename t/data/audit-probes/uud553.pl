my $x = \my $y; $y = 1;  my @l = ($$x, $y = 9); print join(",", map { $_ // "u" } @l), "\n";
