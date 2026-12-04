my @a = (1,2,3); my $r = \$a[1]; sub c { $$r = 9; "c" } my @l = (splice(@a, 1, 1), c()); print join(",", map { $_ // "u" } @l), "\n";
