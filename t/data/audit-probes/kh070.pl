our $g = "abc"; my @o = map { substr($g, 1, 1) = "Y" . length($g); print "[$g]"; 0 } 1, 2; print "|\n";
