our $g = "aXbXc"; my $c = 1; if ($c) { for my $i (1, 2) { my @m = ($g =~ /(a)(X)/); print scalar(@m), "[@m]"; } } print "|\n";
