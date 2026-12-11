our $g = "aXbXc"; my $c = 1; if ($c) { for my $i (1, 2) { print scalar($g =~ /X/g) ? pos($g) : "n", ";"; } } print "|\n";
