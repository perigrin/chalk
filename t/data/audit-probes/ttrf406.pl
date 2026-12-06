my $x = 1; sub st { $_[0] = 9 } sub g { &h; join ",", map { $_ // "u" } @_ } sub h { st($x) } print g($x), "\n";
