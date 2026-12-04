my $x = 1; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(do { unless (0) { $x } else { 0 } }), "\n";
