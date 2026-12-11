our $g = "aXbXc"; my @o = map { print scalar($g =~ /X/g) ? pos($g) : "n", ";"; 0 } 1, 2; print "|\n";
