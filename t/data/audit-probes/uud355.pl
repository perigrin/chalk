my $x = 1; my @l = (do { $x if 1 }, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
