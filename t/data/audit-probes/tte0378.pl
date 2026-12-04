my $r = [1, 2]; my @o; push @o, $r->[0], ($r->[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
