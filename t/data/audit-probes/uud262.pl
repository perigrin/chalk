my $x = 1; my $z = 0; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($z ? 0 : $x), c()), "\n";
