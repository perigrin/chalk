our $g = "abc"; my $i = 0; while ($i++ < 2) { substr($g, 1, 1) = "Y" . length($g); print "[$g]"; } print "|\n";
