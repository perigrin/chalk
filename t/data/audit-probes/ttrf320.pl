my $x = 1; package O { sub m { shift; for my $e ($x) { $e = 9 }; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
