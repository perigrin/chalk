sub g { local $_ = 'z'; $_ .= '?'; print "<$_>" } my @a = ('ab', 'cd'); for (@a) { g(); $_ .= '!'; print "[$_]" } print "[@a]\n";
