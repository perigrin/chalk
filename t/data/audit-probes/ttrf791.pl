my $x = {k => [1]}; package O { sub m { shift; $x->{k}[0] = 9; join ",", map { $_ // "u" } @_ } } print O->m($x->{k}[0]), "\n";
