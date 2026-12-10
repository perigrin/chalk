my @a = ('ab', 'cd'); my @b = @a; for (@b) { s/./X/ } print "[@a][@b]\n";
