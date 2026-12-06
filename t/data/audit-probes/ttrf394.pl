my $x = 1; sub st { $_[0] = 9 } sub g { st($x); join ",", map { $_ // "u" } @_ } print g($x), "\n";
