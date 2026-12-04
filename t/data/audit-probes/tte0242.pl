my @x = (1, 2); my $i = 0; my @o; push @o, $x[$i], ($x[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
