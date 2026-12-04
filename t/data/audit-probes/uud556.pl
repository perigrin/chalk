my $x = \my $y; $y = 1;  sub c { $y = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($$x, c()), "\n";
