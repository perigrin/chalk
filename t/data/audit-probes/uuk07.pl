my $x = 1; my $z = 1; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(($z ? $x : 0)), "\n";
