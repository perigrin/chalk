our @ga = (1, 2); my @o = map { my $n = push @ga, scalar(@ga); print "[$n][@ga]"; 0 } 1, 2; print "|\n";
