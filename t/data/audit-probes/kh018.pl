our $g = "aXbXc"; my $c = 1; for my $i (1, 2) { if ($c) { my @m = ($g =~ /(a)(X)/); print scalar(@m), "[@m]"; } } print "|\n";
