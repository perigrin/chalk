my $x = 1; my $y = 5; sub f { join(",", @_) } print f(my ($p, $q) = split(/,/, "7,8")), "\n";
