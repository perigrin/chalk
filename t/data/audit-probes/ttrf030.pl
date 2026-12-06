my $x = 1; sub g { $x = undef; join ",", map { $_ // "u" } @_ } print g($x), "\n";
