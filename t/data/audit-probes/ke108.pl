my @a = ('ab', 'cd'); my @o = map { tr/a-z/A-Z/; $_ } @a; print "@o|@a\n";
