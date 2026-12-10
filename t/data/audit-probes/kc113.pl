my @a = (3, 1, 2); for (sort { $a <=> $b } @a) { $_ *= 10 } print "@a\n";
