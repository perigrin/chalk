my @a = (1,2,3); my $r = \$a[2]; sub c { $$r = 9; "c" } my @l = (pop(@a), c()); print join(",", map { $_ // "u" } @l), "\n";
