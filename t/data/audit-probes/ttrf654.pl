my %x = (k => 1); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x{j} = 5 } print g($x{k}), "\n";
