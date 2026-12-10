my @a = (1, 2, 3); my @r = map { \$_ } @a; ${ $r[2] } = 'c'; pop @a; print "@a ${ $r[2] }\n";
