our $x = 1; sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $main::x = 9 } print g($x), "\n";
