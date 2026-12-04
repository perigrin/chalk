my @a = (1,2,3); my @l = ($a[-1], push @a, 9); print join(",", map { $_ // "u" } @l), "\n";
