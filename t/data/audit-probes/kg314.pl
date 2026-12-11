sub h { $_[0] .= '!' } sub g { goto &h } my @a = ('ab', 'cd'); my @o = map { g($_); $_ } @a; print "[@o][@a]\n";
