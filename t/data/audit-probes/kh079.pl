our @ga = (1, 2); my $c = 1; if ($c) { my $n = push @ga, scalar(@ga); print "[$n][@ga]"; } print "|\n";
