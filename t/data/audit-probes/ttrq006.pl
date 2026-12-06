our $x = 1; our @x = (2); our ($y, @y); *y = *x; $y = 5; push @y, 3; print "$x @x\n";
