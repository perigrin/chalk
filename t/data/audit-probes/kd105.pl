my @a = (1 .. 3); my @r = map { \$_ } @a; splice @a, 1, 1; ${ $r[2] } = 'z'; print "@a ${$r[1]}\n";
