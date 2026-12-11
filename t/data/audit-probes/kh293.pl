our $g = "abc"; for my $i (1, 2) { my $n = ($g =~ y/a-c//); print "[$n]"; $g =~ y/a-c/A-C/ } print "|\n";
