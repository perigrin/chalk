my $x = 1; package O { sub m { shift; $x **= 2; $x <<= 1; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
