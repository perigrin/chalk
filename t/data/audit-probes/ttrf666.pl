my %x = (k => 1); package O { sub m { shift; $_++ for values %x; join ",", map { $_ // "u" } @_ } } print O->m($x{k}), "\n";
