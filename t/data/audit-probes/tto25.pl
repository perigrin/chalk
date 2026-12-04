my $x = 1; my $y = 5; sub f { $_[0] . $_[1] } print f((($x, $y) = ($y, $x))), f($x, $y), "\n";
