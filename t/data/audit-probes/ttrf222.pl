my $x; my $u; package O { sub m { shift; $x //= 9; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
