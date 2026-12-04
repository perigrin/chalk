my $x = 1; sub lx :lvalue { $x } sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(lx(), c()), "\n";
