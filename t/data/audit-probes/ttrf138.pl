my $x = "ab"; package O { sub m { shift; $x =~ tr/a/z/; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
