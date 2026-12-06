my $x = "ab"; package O { sub m { shift; $x =~ s/a/z/; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
