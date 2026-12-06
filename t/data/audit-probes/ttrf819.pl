my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { { local $_ = 5; $x = $_ } } print g($x), "\n";
