my $x = 1; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(do { my $t = 0; $x }), "\n";
