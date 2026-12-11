our $g = "aXbXc"; my @o = map { my @m = ($g =~ /(a)(X)/); print scalar(@m), "[@m]"; 0 } 1, 2; print "|\n";
