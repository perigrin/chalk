my $x = 1; my $z = 1; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(($z and $x)), "\n";
