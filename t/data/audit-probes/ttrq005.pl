our $x = 1; our @x = (2); our $y; our @y = (9); *y = \$x; print "$y @y\n";
