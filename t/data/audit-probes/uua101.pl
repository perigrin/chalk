my $s = "abc"; print "a\n" if index($s, "a") == 0; print "b\n" unless index($s, "a"); print "c\n" if !index($s, "a"); print "d\n" if rindex($s, "c") == -1; print "e\n" if rindex($s, "z") < 0;
