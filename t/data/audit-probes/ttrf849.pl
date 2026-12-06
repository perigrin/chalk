my $x = 1; sub g { undef $x for 1; join ",", map { $_ // "u" } @_ } print g($x), "\n";
