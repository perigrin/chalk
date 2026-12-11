our $g = "aXbXc"; my $i = 0; while ($i++ < 2) { my @m = ($g =~ /(a)(X)/); print scalar(@m), "[@m]"; } print "|\n";
