our $g = "a"; my @o = map { $g .= "."; $g x= 1; print "[$g]"; 0 } 1, 2; print "|\n";
