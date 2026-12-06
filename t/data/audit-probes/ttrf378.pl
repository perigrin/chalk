my $x = 1; sub st { $x = 9 } sub g { &h; join ",", map { $_ // "u" } @_ } sub h { st() } print g($x), "\n";
