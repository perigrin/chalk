my $x = "ab"; package O { sub m { shift; chop $x; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
