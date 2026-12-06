my $x = 1; package O { sub m { shift; my $i = 0; while ($i++ < 1) { undef $x }; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
