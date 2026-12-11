our $g = "aXbXc"; for my $i (1, 2) { my @m = ($g =~ /X/g); print scalar(@m), "[@m]"; } print "|\n";
