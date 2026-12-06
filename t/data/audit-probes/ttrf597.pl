my @x = (1, 2); print join(",", grep { push @x, 3; 1 } @x), "\n";
