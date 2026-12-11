my @a = ("a\n", "b\n"); my @o = map { chomp; $_ } @a; print "[@o][@a]\n";
