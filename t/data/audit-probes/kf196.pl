my @a = ('ab', 'cd'); my @o = map { s/./X/; $_ } reverse @a; print "[@o][@a]\n";
