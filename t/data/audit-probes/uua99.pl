my $s = "abc"; print "y\n" if index($s, "a") >= 0; print "n\n" if index($s, "z") == -1; print "p\n" if index($s, "a") > -1; print "q\n" if index($s, "a") != -1;
