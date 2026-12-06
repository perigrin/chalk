my $x = 1; my $y = 5; sub f { join(",", @_) } print f($x, (($y, $x) = split(/,/, "7,8"))), "\n";
