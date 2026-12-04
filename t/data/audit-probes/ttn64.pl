my $x = 1; my $y = 5; sub f { join(",", @_) } print f((($x, $y) = ($y, $x)), $x = 7), "\n";
