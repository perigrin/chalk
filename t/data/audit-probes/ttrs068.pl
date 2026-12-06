my @a = (1, 2, 3); sub set { $_[0] = 9 } set(@a[grep { $_ } 0 .. 2]); print "@a\n";
