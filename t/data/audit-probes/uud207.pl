my @a = (1,2,3); sub c { push @a, 9; "c" } my @l = (scalar(@a), c()); print join(",", map { $_ // "u" } @l), "\n";
