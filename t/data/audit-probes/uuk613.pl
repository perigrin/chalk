my $x = 1; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(reverse($x, 2)), "\n";
