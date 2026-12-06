my $x = 1; package O { sub m { shift; $x ||= 9; $x &&= 8; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
