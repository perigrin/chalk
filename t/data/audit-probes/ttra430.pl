my $x = 1; sub c { $x = 9; "c" } sub f { join ",", @_ } print &f($x, c()), "\n";
