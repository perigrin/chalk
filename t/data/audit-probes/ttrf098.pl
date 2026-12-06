my $x = "ab"; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { chop $x } print g($x), "\n";
