our $g = "aa"; my @a = ("zz"); for $g (@a) { $g =~ s/z/y/; print "[$g]" } print "[$g][@a]\n";
