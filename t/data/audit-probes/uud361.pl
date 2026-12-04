my $x = 1; my @l = (do { unless (0) { $x } else { 0 } }, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
