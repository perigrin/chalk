my $x = 1; my $y = 5; my @l = ((($x, $y) = ($y, $x)), $x++); print "@l\n";
