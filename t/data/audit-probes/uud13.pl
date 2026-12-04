my @a = (1,2,3); my $r = \$a[2]; my @l = (pop(@a), $$r = 9); print join(",", map { $_ // "u" } @l), "\n";
