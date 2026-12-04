my @a = (1,2,3); $#a++; print scalar(@a), "\n"; $#a -= 2; print "@a\n"; @a = (); print "e\n" unless @a;
