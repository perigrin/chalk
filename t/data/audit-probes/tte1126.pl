my $x = 1; my $r = \$x; my @o; push @o, $x, ($$r++); print join(",", map { $_ // "u" } @o), "\n";
