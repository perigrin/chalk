my $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { my $i = 0; while ($i++ < 1) { undef $x } } print g($x), "\n";
