my %x = (k => 1); sub g { $_++ for values %x; join ",", map { $_ // "u" } @_ } print g($x{k}), "\n";
