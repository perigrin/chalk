my @a = (1,2,3); my $r = \$a[1]; my @l = (splice(@a, 1, 1), $$r = 9); print join(",", map { $_ // "u" } @l), "\n";
