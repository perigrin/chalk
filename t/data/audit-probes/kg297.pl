sub g { $_ .= '!' } my @a = ('ab'); my @b = ('cd'); for (@a, @b) { g(); print "[$_]" } print "[@a @b]\n";
