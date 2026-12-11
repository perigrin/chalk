our $g = "aa"; for my $i (1, 2) { $g =~ s/a/b/; $g =~ s/a/c/; print "[$g]"; } print "|\n";
