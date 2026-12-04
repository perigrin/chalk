my $x = "a"; sub c { $x = 9; "c" } sub f { "@_" } print f($x =~ s/z/b/r, c()), "\n";
