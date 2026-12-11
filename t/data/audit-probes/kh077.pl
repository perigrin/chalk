our @ga = (1, 2, 3, 4); my @o = map { my @r = splice(@ga, 0, 1); print "[@r][@ga]"; 0 } 1, 2; print "|\n";
