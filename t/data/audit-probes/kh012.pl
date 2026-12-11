my $s = "aXbXc"; my $c = 1; if ($c) { for my $i (1, 2) { print scalar($s =~ /X/g) ? pos($s) : "n", ";"; } } print "|\n";
