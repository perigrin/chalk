my $x = 1; package O { sub m { shift; eval { $x = 9; die "d\n" }; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
