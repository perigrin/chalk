my $x = {k => 1}; package O { sub m { shift; undef $x->{k}; join ",", map { $_ // "u" } @_ } } print O->m($x->{k}), "\n";
