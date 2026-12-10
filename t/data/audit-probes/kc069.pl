my @a = (1, 2); my @r = \(@a); ${ $r[1] } *= 10; print "@a\n";
