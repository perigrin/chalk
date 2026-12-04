my $x = 1; my $y = 5; my @l = ($y, (($x, $y) = ($y, $x))); print "@l\n";
