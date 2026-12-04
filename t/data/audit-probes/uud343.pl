my $x = 1; my @l = (do { my $t = 0; $x }, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
