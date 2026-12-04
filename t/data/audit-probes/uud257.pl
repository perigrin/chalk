my $x = 1; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g((1 ? $x : 0)), "\n";
