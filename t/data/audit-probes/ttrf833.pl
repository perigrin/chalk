my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { eval { $x = 9; die "d\n" } } print g($x), "\n";
