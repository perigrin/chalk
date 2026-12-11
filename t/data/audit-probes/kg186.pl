my @n = ('x', 'y', 'z'); my @a = (0, 1); for my $e (@a) { print "<$n[$e]>"; $e++; print "[$e]<$n[$e]>" } print "[@a]\n";
