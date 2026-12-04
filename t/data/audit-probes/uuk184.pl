my @x = (1); my $r = \@x; my @l = map { $_ // "u" } @x, do { $r->[0] = 9; "d" }; print join(",", @l), "\n";
