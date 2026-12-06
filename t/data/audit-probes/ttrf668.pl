my %x = (k => 1); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $_++ for values %x } print g($x{k}), "\n";
