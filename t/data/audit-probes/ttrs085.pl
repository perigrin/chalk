my @a = (1, 2, 3); my $c = 1; sub set { $_[0] = 9 } set($c ? @a : ()); print "@a\n";
