my $x = 1; package O { sub m { shift; my $q = \$x; $$q = 9; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
