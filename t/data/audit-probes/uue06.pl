my ($a, $b) = (1, 2); for (1..3) { ($a, $b) = ($b, $a + $b) } print "$a $b\n";
