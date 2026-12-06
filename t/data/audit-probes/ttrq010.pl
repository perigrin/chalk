my @a = (1, 2); our @al; *al = \@a; $al[0] = 9; print "@a\n";
