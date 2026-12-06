my $x = 1; package O { sub m { shift; $x = $x + 1 for 1 .. 3; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
