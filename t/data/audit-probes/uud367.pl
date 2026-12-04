my $x = 1; my @l = (scalar($x), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
