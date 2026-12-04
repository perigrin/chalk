my $x = 1; my @l = (do { 1; $x }, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
