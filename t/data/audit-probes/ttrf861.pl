my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { undef $x for 1 } print g($x), "\n";
