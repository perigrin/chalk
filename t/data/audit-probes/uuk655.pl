my $x = 1; sub lx :lvalue { $x } sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(lx()), "\n";
