my @a = ('ab', 'cd'); my @r = map { print join(",", "<", $_, ">"); $_ .= '!'; $_ } @a; print "[@r][@a]\n";
