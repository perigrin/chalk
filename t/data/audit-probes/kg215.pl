our $g = "xx"; for my $i (1) { if ($i) { my @l = ($g =~ s/x/y/r); print scalar(@l) } } print "|\n";
