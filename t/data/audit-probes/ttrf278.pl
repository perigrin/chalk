my $x = 1; my $rx = \$x; package O { sub m { shift; $$rx = 9; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
