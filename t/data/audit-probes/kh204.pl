my @a = ('ab', 'cd'); my @o = map { vec($_, 0, 8) = 89; $_ } @a; print "[@o][@a]\n";
