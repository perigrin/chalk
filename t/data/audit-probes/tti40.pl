my ($a, $b) = (0, 1); my @f; for (1..10) { push @f, $a; ($a, $b) = ($b, $a + $b) } print "@f\n";
