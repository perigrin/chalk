my @a = (1, 2, 3); sub set { $_[0] = 9 } my @i = (1, 2); set(@a[@i]); print "@a\n";
