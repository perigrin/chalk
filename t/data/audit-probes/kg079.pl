my @a = ('ab', 'cd'); my @r = map { printf "<%s|%s>", $_, $_; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
