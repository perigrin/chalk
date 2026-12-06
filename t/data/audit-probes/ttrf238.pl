my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x x= 3 } print g($x), "\n";
