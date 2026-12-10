sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); my @o = map { g($_); $_ } @a; print "[@o][@a]\n";
