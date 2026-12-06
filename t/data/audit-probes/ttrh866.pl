my %x = (k => 1); local $x{k}; if ($x{k}++) { print "t\n" } else { print "f\n" }
