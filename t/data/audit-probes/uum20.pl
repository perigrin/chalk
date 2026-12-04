my $x = 1; my $c = sub { $x = 5 }; sub f { $_[1]->(); $_[0] } print f($x, $c), "\n";
