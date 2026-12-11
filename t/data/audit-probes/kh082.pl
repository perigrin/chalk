our @ga = (1, 2); my $c = 1; if ($c) { for my $i (1, 2) { my $n = push @ga, scalar(@ga); print "[$n][@ga]"; } } print "|\n";
