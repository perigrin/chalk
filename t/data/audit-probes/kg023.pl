my @a = ('ab', 'cd'); my @r = map { eval { die [$_] }; print "<$@->[0]>"; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
