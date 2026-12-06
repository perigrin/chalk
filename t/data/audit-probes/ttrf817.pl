my $x = 1; package O { sub m { shift; { local $_ = 5; $x = $_ }; join ",", map { $_ // "u" } @_ } } print O->m($x), "\n";
