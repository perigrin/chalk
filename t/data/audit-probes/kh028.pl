our $g = "aXbXc"; my @o = map { my @m = ($g =~ /X/g); print scalar(@m), "[@m]"; 0 } 1, 2; print "|\n";
