my $s = "aXbXc"; my $i = 0; while ($i++ < 2) { print scalar($s =~ /X/g) ? pos($s) : "n", ";"; } print "|\n";
