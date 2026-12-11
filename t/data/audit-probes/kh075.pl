our @ga = (1, 2, 3, 4); my $c = 1; if ($c) { for my $i (1, 2) { my @r = splice(@ga, 0, 1); print "[@r][@ga]"; } } print "|\n";
