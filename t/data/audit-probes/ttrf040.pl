my $x = 1; package O { sub m { shift; $x = undef; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
