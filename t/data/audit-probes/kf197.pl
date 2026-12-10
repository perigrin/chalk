my @a = ('ab', 'cd'); my @o = map { s/./X/ if $_ ne 'ef'; $_ } @a, 'ef'; print "[@o][@a]\n";
