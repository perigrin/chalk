my @a = ('ab', 'cd'); my @o = map { $_ .= 'z'; "@a" } @a; print "@o|@a\n";
