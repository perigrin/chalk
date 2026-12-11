our $g = "aa"; our $h; *h = \$g; $h = "zz"; $g =~ s/z/y/; print "[$g]|\n";
