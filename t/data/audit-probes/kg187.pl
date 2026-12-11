my @n = ('x', 'y', 'z'); my @a = (0, 1); for my $e (@a) { print "<@n[$e, $e + 1]>"; $e++; print "[$e]" } print "[@a]\n";
