our @ga = (1, 2); my $i = 0; while ($i++ < 2) { my $n = push @ga, scalar(@ga); print "[$n][@ga]"; } print "|\n";
