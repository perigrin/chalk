my $x = 1; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(grep({ 1 } $x), c()), "\n";
