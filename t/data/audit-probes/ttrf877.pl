my $x = 1; sub g { $x = $x + 1 for 1 .. 3; join ",", map { $_ // "u" } @_ } print g($x), "\n";
