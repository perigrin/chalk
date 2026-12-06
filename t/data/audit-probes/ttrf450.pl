our $x = 1; sub g { $main::x = 9; join ",", map { $_ // "u" } @_ } print g($x), "\n";
