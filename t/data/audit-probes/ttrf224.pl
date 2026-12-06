my $x; my $u; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x //= 9 } print g($x), "\n";
