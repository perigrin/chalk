our @x = (1); our @y; *y = \@x; push @y, 2; print "@x\n";
