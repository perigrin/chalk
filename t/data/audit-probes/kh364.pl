our $g = "aa"; my $i = 0; while ($i++ < 1) { $g = "zz" } print "[$g]"; $g =~ s/z/y/; print "[$g]\n";
