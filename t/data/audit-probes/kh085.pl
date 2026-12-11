our $g2 = 1; sub sh { print "<$g2>" } { local $g2 = $g2 + 1; sh() } sh(); print "|\n";
