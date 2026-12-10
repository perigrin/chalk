my @a = ('ab', 'cd'); my @o = map { $_ .= '!' unless $_ eq 'ef'; $_ } @a, 'ef'; print "[@o][@a]\n";
