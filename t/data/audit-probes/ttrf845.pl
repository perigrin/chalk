my $x = 1; package O { sub m { shift; if ($x) { undef $x }; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
