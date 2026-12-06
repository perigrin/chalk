my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x ||= 9; $x &&= 8 } print g($x), "\n";
