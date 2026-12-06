my $x = 1; my $y = 2; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { ($x, $y) = ($y, $x) } print g($x), "\n";
