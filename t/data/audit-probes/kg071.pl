my @a = ('ab', 'cd'); my @r = map { printf "<%s>", $_; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
