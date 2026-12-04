my $x = "a\n"; sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(chomp($x)), "\n";
