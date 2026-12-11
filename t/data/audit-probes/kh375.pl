our $g = "aa"; undef $g; $g = "zz" if !defined $g; print "[$g]"; $g =~ s/z/y/; print "[$g]\n";
