our $g = "aXbXc"; my $c = 1; if ($c) { my @m = ($g =~ /X/g); print scalar(@m), "[@m]"; } print "|\n";
