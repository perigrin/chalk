our $g2 = 1; sub sh { print "<$g2>" } my $c = 1; if ($c) { for my $i (1, 2) { { local $g2 = $g2 + 1; sh() } sh(); } } print "|\n";
