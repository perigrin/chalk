my @a = ('ab', 'cd'); my @r = map { print STDOUT "<$_>"; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
