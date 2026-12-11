our $g = "xx"; for (1) { my @l = ($g =~ s/x/y/r); print scalar(@l), "[@l]"; } print "|\n";
