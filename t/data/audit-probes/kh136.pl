our $g = "aa"; for my $i (1, 2) { my @l = ($g =~ s/a/b/); print scalar(@l), "[@l][$g]"; } print "|\n";
