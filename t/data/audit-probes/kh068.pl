our $g = "abc"; my $c = 1; if ($c) { for my $i (1, 2) { substr($g, 1, 1) = "Y" . length($g); print "[$g]"; } } print "|\n";
