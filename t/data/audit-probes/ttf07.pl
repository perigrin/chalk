my $x = "a"; sub c { $x = 9; "c" } sub f { "@_" } print f($x =~ s/a/b/r, c()), "\n";
