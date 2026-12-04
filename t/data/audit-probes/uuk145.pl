my $x = 1; sub rf { \$x } sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(${rf()}), "\n";
