our $g = "abc"; substr($g, 1, 1) = "Y" . length($g); print "[$g]"; print "|\n";
