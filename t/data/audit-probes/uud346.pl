my $x = 1; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(do { my $t = 0; $x }, c()), "\n";
