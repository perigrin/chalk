our @ga = (1, 2, 3, 4); my $i = 0; while ($i++ < 2) { my @r = splice(@ga, 0, 1); print "[@r][@ga]"; } print "|\n";
