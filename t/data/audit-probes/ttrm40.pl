my @a = (3, 1, 2); sub m1 { $_[0] = 9 } m1(sort @a); print "@a\n";
