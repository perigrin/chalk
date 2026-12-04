my $x = 1; sub f { $x++; "$_[0]$_[1]" } print f($x + 0, $x), "\n";
