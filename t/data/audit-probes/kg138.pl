my @a = (1, 2); my @o = map { my $s = sprintf("abc%n", $_); $_ } @a; print "[@o][@a]\n";
