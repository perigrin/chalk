my $x = 1; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(do { unless (0) { $x } else { 0 } }, c()), "\n";
