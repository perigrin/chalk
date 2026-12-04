my $x = 1; my $y = 5; sub f { join(",", @_) } print f($x, scalar(($x, $y) = ($y, $x))), "\n";
