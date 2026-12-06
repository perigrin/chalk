my @x = (1, 2); print join(",", map { unshift @x, 0; $_ // "u" } @x), "\n";
