our $g = "aa"; for my $i (1, 2) { my $r = $g =~ s/a/b/r; print "[$r]"; $g = $r } print "|\n";
