my $x = "a"; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(sprintf("%s", $x)), "\n";
