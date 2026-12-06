my @a = (3, 1, 2); @a = reverse sort { $a <=> $b } @a; print "@a\n";
