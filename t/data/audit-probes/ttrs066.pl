my @a = (1, 2, 3); sub set { $_[0] = 9 } set(@a[0 .. $#a]); print "@a\n";
