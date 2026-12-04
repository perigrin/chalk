my @a = (1,2,3); my $r = \$a[0]; my @l = (shift(@a), $$r = 9); print join(",", map { $_ // "u" } @l), "\n";
