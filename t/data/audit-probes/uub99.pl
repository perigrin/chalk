my ($x, $y) = (4, 0); my @l = grep { 1 } ($y = $x + 1), ($y = 7); print "@l\n";
