my $x = "ab"; package O { sub m { shift; pos($x) = 1; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
