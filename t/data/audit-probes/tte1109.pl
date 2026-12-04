my $x = 0; my @o; push @o, $x, ($x ||= 5); print join(",", map { $_ // "u" } @o), "\n";
