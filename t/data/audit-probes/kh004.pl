our $g = "aXbXc"; my $c = 1; for my $i (1, 2) { if ($c) { print scalar($g =~ /X/g) ? pos($g) : "n", ";"; } } print "|\n";
