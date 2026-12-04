my @a = (1, 2, 3); { local $" = "-"; print "@a "; } { local $, = "+"; print @a; print "\n"; } { local $\ = "!\n"; print "x"; } { local $" = ""; print "@a\n"; }
