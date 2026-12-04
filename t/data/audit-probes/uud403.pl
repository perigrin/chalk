my $x = 1; my @l = (($x += 1), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
