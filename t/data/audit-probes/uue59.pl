my @a = (1,2,3); my @b = splice(@a, 1); print "@a|@b\n"; splice(@a, 1, 0, 7, 8); print "@a\n"; splice(@a, -1, 1, 9); print "@a\n"; splice(@a, 1, 1); print "@a\n";
