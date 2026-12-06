my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $_ = 9 for $x } print g($x), "\n";
