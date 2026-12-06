my $x = 1; sub g { $x **= 2; $x <<= 1; join ",", map { $_ // "u" } @_ } print g($x), "\n";
