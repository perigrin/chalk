my $x = [1];  sub c { $x->[0] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x->@*, c()), "\n";
