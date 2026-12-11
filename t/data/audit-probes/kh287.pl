our $g = "aa"; sub w { for my $i (1, 2) { $g =~ s/a/b/; print "[$g]"; } } w(); print "|\n";
