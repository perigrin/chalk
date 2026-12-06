my $x = 1; sub g { $_ = 9 for $x; join ",", map { $_ // "u" } @_ } print g($x), "\n";
