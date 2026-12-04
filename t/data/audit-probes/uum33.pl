my $x = 5; sub f { local $_ = $_[0]; $_++; $_ } print f($x), $x, "\n"; for ($x) { print f($_), $_ } print "\n";
