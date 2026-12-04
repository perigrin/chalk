my $x = 1; sub id { $_[0] } sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(id($x)), "\n";
