my $x = 1; sub g { $x = 0; join ",", map { $_ // "u" } @_ } print g(!$x), "\n";
