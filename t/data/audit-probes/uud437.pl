my $x = "a"; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(substr($x, 0, 1)), "\n";
