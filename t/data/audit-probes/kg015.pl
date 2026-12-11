my @a = ('ab', 'cd'); my @r = map { eval { die "<$_>\n" }; print $@ =~ s/\n//r; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
