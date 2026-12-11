our $g = "aa"; { local $g = "zz"; $g =~ s/z/y/; print "[$g]"; } print "[$g]|\n";
