my @a = ('ab', 'cd'); for (@a, 'ef') { s/./X/ unless $_ eq 'ef' } print "[@a]\n";
