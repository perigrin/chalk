my @x = ("a"); my @l = (($x[0] =~ s/z/b/r), ($x[0] = 9)); print "@l\n";
