local $_ = 1; my @o; push @o, $_, ($_ = 9); print join(",", map { $_ // "u" } @o), "\n";
