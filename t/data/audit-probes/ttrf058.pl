my $x = 1; sub g { $x++; join ",", map { $_ // "u" } @_ } print g($x), "\n";
