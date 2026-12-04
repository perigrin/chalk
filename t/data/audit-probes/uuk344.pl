our $x = 1; my $g = \*x; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($$g, c()), "\n";
