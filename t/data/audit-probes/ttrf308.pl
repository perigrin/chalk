my $x = 1; my $rx = \$x; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { undef $x } print g($$rx), "\n";
