my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { for my $e ($x) { $e = 9 } } print g($x), "\n";
