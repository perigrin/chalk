my $x = 1; sub rx { $x } sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(rx()), "\n";
