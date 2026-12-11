my $s = "aXbXc"; my $c = 1; for my $i (1, 2) { if ($c) { print scalar($s =~ /X/g) ? pos($s) : "n", ";"; } } print "|\n";
