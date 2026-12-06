my @x = (1, 2); print join(",", map { push @x, 3; $_ // "u" } @x), "\n";
