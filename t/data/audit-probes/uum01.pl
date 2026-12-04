my $x = 1; sub f { "@_" } sub c { $x = 5; 0 } print f($x++, c()), "$x\n";
