my $x = 1; my $rx = \$x; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $$rx = 9 } print g($x), "\n";
