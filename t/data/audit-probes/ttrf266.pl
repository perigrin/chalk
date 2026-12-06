my $x = "ab"; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { pos($x) = 1 } print g($x), "\n";
