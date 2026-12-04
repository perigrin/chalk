my $x = 1; my @o; push @o, scalar($x), ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
