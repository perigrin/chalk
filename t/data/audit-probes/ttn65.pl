my $x = 1; my $y = 5; my @l = ($x, (($x, $y) = ($y, $x))); print "@l\n";
