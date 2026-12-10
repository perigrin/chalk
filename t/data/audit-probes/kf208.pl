my @a = ('cd', 'ab'); my @o = sort { $a cmp $b } map { s/./X/r } @a; print "[@o][@a]\n";
