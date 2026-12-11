my $s = "aXbXc"; my @o = map { print scalar($s =~ /X/g) ? pos($s) : "n", ";"; 0 } 1, 2; print "|\n";
