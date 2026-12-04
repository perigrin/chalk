my $x = 1; sub f { $_[0] = 7; "@_" } print f($x + 0), f("$x"), f($x), "$x\n";
