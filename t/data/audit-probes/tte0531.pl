my $x = 1; my @o; push @o, do { $x }, ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
