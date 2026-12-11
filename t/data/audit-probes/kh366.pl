our $g = "aa"; { local $g = "zz"; print "[$g]" } $g =~ s/a/b/; print "[$g]\n";
