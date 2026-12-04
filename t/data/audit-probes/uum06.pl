my $x = 1; sub f { my $v = shift; $x = 9; $v } print f($x), f($x + 1), f($x++), "$x\n";
