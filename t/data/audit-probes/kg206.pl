our $g = "xx"; for my $i (1) { print "[", join(",", $g =~ s/x/y/r), "]"; } print "|\n";
