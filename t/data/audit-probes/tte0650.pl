my $x = 1; my $t; my @o; push @o, ($t = $x), ($t = 9); print join(",", map { $_ // "u" } @o), "\n";
