my @x = (1, 2); my $r = \@x; my @o; push @o, $$r[0], ($x[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
