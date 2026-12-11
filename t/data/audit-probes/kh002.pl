our $g = "aXbXc"; my $c = 1; if ($c) { print scalar($g =~ /X/g) ? pos($g) : "n", ";"; } print "|\n";
