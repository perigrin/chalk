my @a = (3, 1, 2); @a = sort { $a <=> $b } @a; print "[@a]"; @a = reverse @a; print "[@a]\n";
