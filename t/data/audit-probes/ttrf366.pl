my $x = 1; sub st { $x = 9 } sub g { st(); join ",", map { $_ // "u" } @_ } print g($x), "\n";
