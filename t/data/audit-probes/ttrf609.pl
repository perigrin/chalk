my @x = (1, 2); print join(",", grep { unshift @x, 0; 1 } @x), "\n";
