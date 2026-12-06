my $x = "a\n"; package O { sub m { shift; chomp $x; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
