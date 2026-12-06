our $x = 1; sub g { local $x; join ",", map { $_ // "u" } @_ } print g($x), "\n";
