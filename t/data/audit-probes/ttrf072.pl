my $x = 1; sub g { $x .= "a"; join ",", map { $_ // "u" } @_ } print g($x), "\n";
