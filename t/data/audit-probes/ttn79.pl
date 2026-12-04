my $x = 1; my $y = 5; for my $e ($x, (($x, $y) = ($y, $x))) { print $e } print "\n";
