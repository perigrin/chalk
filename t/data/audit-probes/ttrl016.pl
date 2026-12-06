my @a = (1, 2, 3); { local $, = ":"; local $" = "-"; print "@a", @a; } print "\n";
