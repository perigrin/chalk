my $x = 1; my @l = (eval { $x }, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
