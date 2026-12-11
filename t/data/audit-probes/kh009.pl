my $s = "aXbXc"; my $c = 1; if ($c) { print scalar($s =~ /X/g) ? pos($s) : "n", ";"; } print "|\n";
