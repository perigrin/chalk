my $s = "abc"; for my $i (0, 1) { vec($s, $i, 8) = 65 + $i; print "[$s]" } print "\n";
