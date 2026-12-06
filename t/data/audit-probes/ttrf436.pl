our $x = 1; sub g { local $x = 9; join ",", map { $_ // "u" } @_ } print g($x), "\n";
