my $x = 1; sub f { $_[0]++; "@_" } print f($x++), "$x\n";
