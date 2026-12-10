my @a = (1, 2); my @r = \(@a); ${ $r[1] } = 'z'; print "@a\n";
