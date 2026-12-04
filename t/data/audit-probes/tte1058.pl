my $x = 1; my @o; push @o, $x, (do { $_ = 9 for $x; 0 }); print join(",", map { $_ // "u" } @o), "\n";
