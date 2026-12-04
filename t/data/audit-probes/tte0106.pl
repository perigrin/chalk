my $x = 1; my $r = \$x; my @o; push @o, $$r, ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
