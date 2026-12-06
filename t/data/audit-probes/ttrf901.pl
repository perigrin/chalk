my $x = 1; package O { sub m { shift; undef $x if @_ > 0; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
