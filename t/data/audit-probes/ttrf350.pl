my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { my $q = \$x; $$q = 9 } print g($x), "\n";
