my $x = "ab"; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { substr($x, 0, 1) = "z" } print g($x), "\n";
