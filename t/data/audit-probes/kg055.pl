my @a = ('ab', 'cd'); my @r = map { print unpack("A*", pack("A*", $_)); $_ .= '!'; $_ } @a; print "[@r][@a]\n";
