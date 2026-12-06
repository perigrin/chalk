my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x **= 2; $x <<= 1 } print g($x), "\n";
