our $x = 1; sub f { "@_" } sub c { $x = 9; 0 } print f($x, c()), "\n";
