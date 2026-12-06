my @x = (1, 2); print join(",", grep { $_++ for @x; 1 } $x[0]), "\n";
