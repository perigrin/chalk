my @a = (1,2,3); my $r = \$a[0]; sub c { $$r = 9; "c" } my @l = (shift(@a), c()); print join(",", map { $_ // "u" } @l), "\n";
