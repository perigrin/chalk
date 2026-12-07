my @a = (1, 2); { local $" = "-"; print "@a\n" } { local $, = ":"; print @a; print "\n" } print "@a\n";
