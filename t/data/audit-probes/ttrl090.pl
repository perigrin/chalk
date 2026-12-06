my @a = (1, 2, 3); { local $a[1] = 9; print "@a" } print "|@a\n";
