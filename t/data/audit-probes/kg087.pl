my @a = ('ab', 'cd'); my @r = map { printf STDOUT "<%s>", $_; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
