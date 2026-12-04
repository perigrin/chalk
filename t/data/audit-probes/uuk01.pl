my $x = 1; my $z = 0; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(($z ? 0 : $x)), "\n";
