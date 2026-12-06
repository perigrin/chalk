my $x = 1; sub st { $x = 9 } package O { sub m { shift; st(); join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
