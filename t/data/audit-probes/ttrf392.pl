my $x = 1; sub st { undef $x } sub g { &h; join ",", map { $_ // "u" } @_ } sub h { st() } print g($x), "\n";
