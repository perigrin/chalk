sub f { my $c = [@_]; @_ = (); scalar(@$c) } print f(1, 2), "\n";
