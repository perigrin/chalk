my $x = "ab"; package O { sub m { shift; substr($x, 0, 1) = "z"; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
