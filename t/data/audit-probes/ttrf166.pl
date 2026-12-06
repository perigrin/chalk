my $x = 1; my $y = 2; package O { sub m { shift; ($x, $y) = ($y, $x); join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
