my $x = "ab"; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(chop($x)), "\n";
