my @a = ('ab', 'cd'); my @r = map { printf "<%s %s>", $_, "x"; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
