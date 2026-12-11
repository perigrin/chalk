my @a = ('ab', 'cd'); my @r = map { print lc($_), uc $_; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
