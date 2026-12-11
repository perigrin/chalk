our $g = "abc"; my $c = 1; if ($c) { substr($g, 1, 1) = "Y" . length($g); print "[$g]"; } print "|\n";
