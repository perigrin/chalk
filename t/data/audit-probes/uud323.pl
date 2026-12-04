my $x = 1; my $z = 1; sub g { $z = 9; join ",", map { $_ // "u" } @_ } print g(($z &&= $x)), "\n";
