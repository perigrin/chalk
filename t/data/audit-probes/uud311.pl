my $x = 1; my $z; sub g { $z = 9; join ",", map { $_ // "u" } @_ } print g(($z ||= $x)), "\n";
