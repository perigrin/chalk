our @ga = (1, 2, 3, 4); my $c = 1; for my $i (1, 2) { if ($c) { my @r = splice(@ga, 0, 1); print "[@r][@ga]"; } } print "|\n";
