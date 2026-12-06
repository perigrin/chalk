my @x = (1, 2); print join(",", grep { $x[1] = 9; 1 } $x[-1]), "\n";
