my $x = 1; sub rf { \$x } sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(${rf()}, c()), "\n";
