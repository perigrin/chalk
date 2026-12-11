our $g = "aXbXc"; my $i = 0; while ($i++ < 2) { my @m = ($g =~ /X/g); print scalar(@m), "[@m]"; } print "|\n";
