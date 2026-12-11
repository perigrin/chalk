our $g2 = 1; sub sh { print "<$g2>" } my @o = map {; { local $g2 = $g2 + 1; sh() } sh(); 0 } 1, 2; print "|\n";
