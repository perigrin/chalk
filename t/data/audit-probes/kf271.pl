my @a = ('b', 'a'); my @o = sort { $a =~ s/z/Z/; $a cmp $b } @a; print "[@o][@a]\n";
