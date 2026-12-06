my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { if ($x) { undef $x } } print g($x), "\n";
