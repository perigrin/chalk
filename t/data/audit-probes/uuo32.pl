our $x = 1; { local $x = 2; sub f { "@_" } print f($x, $x = 9), "\n"; } print "$x\n";
