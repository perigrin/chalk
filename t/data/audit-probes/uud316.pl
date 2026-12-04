my $x = 1; my $z; sub c { $z = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($z //= $x), c()), "\n";
