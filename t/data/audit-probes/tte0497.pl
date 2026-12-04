my $x = 1; my @o; push @o, ($x && $x), ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
