my $x = 1; package O { sub m { shift; $_ = 9 for $x; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
