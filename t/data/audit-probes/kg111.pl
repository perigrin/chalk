use feature "say"; my @a = ('ab', 'cd'); my @r = map { say "<$_>"; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
