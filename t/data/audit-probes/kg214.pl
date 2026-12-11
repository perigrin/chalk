sub h { scalar @_ } our $g = "xx"; for my $i (1) { print h($g =~ s/x/y/r); } print "|\n";
