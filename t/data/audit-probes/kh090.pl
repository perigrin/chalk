our $g2 = 1; sub sh { print "<$g2>" } my $i = 0; while ($i++ < 2) { { local $g2 = $g2 + 1; sh() } sh(); } print "|\n";
