my $x = 1; sub st { undef $x } sub g { st(); join ",", map { $_ // "u" } @_ } print g($x), "\n";
