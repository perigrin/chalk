our $x = 1; package O { sub m { shift; local $x; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
