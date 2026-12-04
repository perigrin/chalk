my $x = 1; my @l = ((1 ? $x : 0), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
