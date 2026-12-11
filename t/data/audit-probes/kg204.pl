our $g = "xx"; for my $i (1) { my @l = ($g =~ s/x/y/r); print scalar(@l), "[@l][$g]"; } print "|\n";
