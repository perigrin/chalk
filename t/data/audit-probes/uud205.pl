my @a = (1,2,3); my @l = (scalar(@a), push @a, 9); print join(",", map { $_ // "u" } @l), "\n";
