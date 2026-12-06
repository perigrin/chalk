my $x = [1, 2]; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { undef $x } print g($x), "\n";
