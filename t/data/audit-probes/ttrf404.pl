my $x = 1; sub st { $_[0] = 9 } package O { sub m { shift; st($x); join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
