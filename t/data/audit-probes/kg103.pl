my @o; my @a = ('ab', 'cd'); my @r = map { push @o, $_; print "<@o>"; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
