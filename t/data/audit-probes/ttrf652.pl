my %x = (k => 1); package O { sub m { shift; $x{j} = 5; join ",", map { $_ // "u" } @_ } } print O->m($x{k}), "\n";
