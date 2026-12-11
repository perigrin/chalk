our $g = "abc"; my $c = 1; for my $i (1, 2) { if ($c) { substr($g, 1, 1) = "Y" . length($g); print "[$g]"; } } print "|\n";
