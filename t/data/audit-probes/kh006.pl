our $g = "aXbXc"; my $i = 0; while ($i++ < 2) { print scalar($g =~ /X/g) ? pos($g) : "n", ";"; } print "|\n";
