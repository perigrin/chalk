my @a = ('ab', 'cd'); for (@a) { { local $_ = 'z'; print "<$_>" } $_ .= '!'; print "[$_]" } print "[@a]\n";
