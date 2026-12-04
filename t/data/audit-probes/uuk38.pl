my $x = 1; my $z = 1; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($z and $x), c()), "\n";
