my $s = "aXbXc"; print scalar($s =~ /X/g) ? pos($s) : "n", ";"; print "|\n";
