my $s = "abc"; print "[$s]"; vec($s, 0, 8) = 65; print "[$s]\n";
